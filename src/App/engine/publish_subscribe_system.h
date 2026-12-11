#pragma once
#include <algorithm>
#include <atomic>
#include <boost/asio.hpp>
#include <map>
#include <vector>
namespace gdl {
	namespace engine {
		template <typename T>
		class PubSubSystem {
		   public:
			struct Subscription {
				std::function<void(const T&)> handler;
				std::atomic<bool> active{true};
			};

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
									// 再次检查 active：保证 Unsubscribe 之后尚未开始的 handler 不再被调用。
									// 注意这不覆盖“已进入 handler”的在途窗口——其安全性依赖
									// 所有者先停引擎/排空再析构的关停顺序（见 Ed2kPersistence 生命周期测试）；
									// Unsubscribe 必须保持非阻塞（被闸门挂起的 handler 合约，等待式取消会死锁）。
									if (sub->active.load()) {
										sub->handler(message);
									}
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
