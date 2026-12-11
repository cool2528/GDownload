#pragma once
#include <algorithm>
#include <atomic>
#include <boost/asio.hpp>
#include <condition_variable>
#include <map>
#include <mutex>
#include <vector>
namespace gdl {
	namespace engine {
		template <typename T>
		class PubSubSystem {
		   public:
			struct Subscription {
				std::function<void(const T&)> handler;
				std::atomic<bool> active{true};
				// 在途 handler 计数：Unsubscribe 据此等待已进入 handler 执行完毕，
				// 避免“检查 active 已通过、handler 尚未跑完”窗口内的 UAF（镜像
				// Aria2cWebSocketClient::SynchronizedStateCallback 的做法）。
				std::mutex mutex;
				std::condition_variable idle;
				unsigned active_callbacks{0};
			};

			// 当前线程正在执行的订阅（thread_local 链式保存/恢复），供 Unsubscribe 识别自调场景
			inline static thread_local const Subscription* invoking_subscription = nullptr;

		   private:
			boost::asio::io_context& io_context_;
			boost::asio::io_context::strand strand_;
			std::map<std::string, std::vector<std::shared_ptr<Subscription>>> subscribers_;

		   public:
			explicit PubSubSystem(boost::asio::io_context& io_context) : io_context_(io_context), strand_(io_context) {}
			~PubSubSystem() {}
			void Publish(const std::string& topic, T message) {
				boost::asio::post(strand_, [this, topic, message = std::move(message)]() {
					auto it = subscribers_.find(topic);
					if (it != subscribers_.end()) {
						for (auto& sub : it->second) {
							if (sub->active.load()) {
								boost::asio::post(io_context_, [sub, message]() {
									{
										std::lock_guard lock(sub->mutex);
										if (!sub->active.load()) {
											return;
										}
										++sub->active_callbacks;
									}
									const Subscription* previous = invoking_subscription;
									invoking_subscription			 = sub.get();
									try {
										sub->handler(message);
									} catch (...) {
										invoking_subscription = previous;
										{
											std::lock_guard lock(sub->mutex);
											--sub->active_callbacks;
										}
										sub->idle.notify_all();
										throw;
									}
									invoking_subscription = previous;
									{
										std::lock_guard lock(sub->mutex);
										--sub->active_callbacks;
									}
									sub->idle.notify_all();
								});
							}
						}
					}
				});
			}

			std::shared_ptr<Subscription> Subscribe(const std::string& topic, std::function<void(const T&)> handler) {
				auto subscription	  = std::make_shared<Subscription>();
				subscription->handler = std::move(handler);

				boost::asio::post(strand_,
								  [this, topic, subscription]() { subscribers_[topic].push_back(subscription); });

				return subscription;
			}

			void Unsubscribe(std::shared_ptr<Subscription> subscription) {
				if (!subscription) {
					return;
				}
				subscription->active.store(false);
				// 等待已进入 handler 的在途调用执行完毕后才返回；此后新派发必在
				// active 检查处跳过，调用方才可以安全析构 handler 捕获的 owner。
				// 若本次 Unsubscribe 来自 handler 自身线程，等待时排除自己（其后
				// handler 帧仍在执行，无法等待自己，语义与 SynchronizedStateCallback 一致）。
				{
					std::unique_lock lock(subscription->mutex);
					const bool called_from_callback = invoking_subscription == subscription.get();
					subscription->idle.wait(lock, [&] {
						return subscription->active_callbacks <= (called_from_callback ? 1u : 0u);
					});
				}
				boost::asio::post(strand_, [this, subscription]() {
					for (auto& [_, subscribers] : subscribers_) {
						subscribers.erase(std::remove_if(subscribers.begin(), subscribers.end(),
														 [](const auto& sub) { return !sub || !sub->active.load(); }),
										  subscribers.end());
					}
				});
			}
		};
	}  // namespace engine

}  // namespace gdl
