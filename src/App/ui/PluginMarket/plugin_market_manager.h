#pragma once
#include <QAbstractListModel>
#include <QObject>
#include <QSortFilterProxyModel>
#include <atomic>
#include <memory>
#include <string>
#include <vector>

#include "PluginManager/market/plugin_market_service.h"
#include "singleton.hpp"

class QQmlEngine;

namespace gdl {
	namespace ui {
		namespace market {

			// 市场列表模型：暴露每个插件的元数据 + 本地状态给 QML
			class PluginMarketModel : public QAbstractListModel {
				Q_OBJECT

			   public:
				// Roles 需为 public：过滤代理（PluginMarketFilterProxy）要按角色取行数据
				enum Roles {
					NameRole = Qt::UserRole + 1,
					DisplayNameRole,
					DescriptionRole,
					AuthorRole,
					VerifiedRole,
					TypeRole,
					LatestVersionRole,
					InstalledVersionRole,
					StateRole,		 // 0=Available 1=Installed 2=UpdateAvailable 3=Busy
					EnabledRole,
					TagsRole,
					ProgressRole,	 // 安装进度 0-100，-1 表示无
					StageRole
				};

			   public:
				explicit PluginMarketModel(QObject* parent = nullptr);
				int rowCount(const QModelIndex& parent = QModelIndex()) const override;
				QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
				QHash<int, QByteArray> roleNames() const override;

				// 用市场项全量刷新
				void SetItems(const std::vector<gdl::market::MarketItem>& items);
				// 更新某插件的忙碌/进度态
				void SetBusy(const QString& name, int progress, const QString& stage);
				void ClearBusy(const QString& name);

			   private:
				struct Row {
					gdl::market::MarketItem item;
					bool busy{false};
					int progress{-1};
					QString stage;
				};
				int IndexOf(const QString& name) const;

			   private:
				QVector<Row> rows_;
			};

			// 市场列表过滤代理：搜索文本 + 筛选标签统一在模型层过滤（此前 QML 用 delegate
			// 可见性过滤，GridView 不重排留白、且搜索框完全未接线）。
			// filterMode: 0=全部 1=已安装 2=可更新（与页面 filterIndex 对齐）。
			class PluginMarketFilterProxy : public QSortFilterProxyModel {
				Q_OBJECT

			   public:
				explicit PluginMarketFilterProxy(QObject* parent = nullptr);
				void SetSearchText(const QString& text);
				void SetFilterMode(int mode);

			   protected:
				bool filterAcceptsRow(int source_row, const QModelIndex& source_parent) const override;

			   private:
				QString search_text_;
				int filter_mode_{0};
			};

			// 插件市场管理器：QML 入口，异步执行注册表拉取与安装/卸载，操作后热重载插件
			class PluginMarketManager : public QObject, public Singleton<PluginMarketManager> {
				Q_OBJECT
				SINGLETON_DECLARE(PluginMarketManager)
				Q_PROPERTY(PluginMarketFilterProxy* model READ model CONSTANT)
				Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

			   public:
				~PluginMarketManager() override;

				// 由 MainWindow 传入插件目录与数据目录
				void Initialize(const QString& plugins_dir, const QString& data_dir);

				PluginMarketFilterProxy* model() const { return filter_proxy_; }
				bool busy() const { return busy_.load(); }

				// 拉取注册表并刷新模型
				Q_INVOKABLE void refresh();
				// 安装/更新到最新版
				Q_INVOKABLE void install(const QString& name);
				// 卸载
				Q_INVOKABLE void uninstall(const QString& name);
				// 启用/禁用
				Q_INVOKABLE void setEnabled(const QString& name, bool enabled);
				// 列表过滤（QML 搜索框/筛选标签调用；过滤在代理模型层完成）
				Q_INVOKABLE void setSearchText(const QString& text);
				Q_INVOKABLE void setFilterMode(int mode);

			   Q_SIGNALS:
				void busyChanged();
				void refreshFinished(bool success, const QString& message);
				void operationFinished(const QString& name, bool success, const QString& message);

			   private:
				explicit PluginMarketManager(QObject* parent = nullptr);
				// 官方源 + 国内镜像的注册表地址
				std::vector<std::string> RegistryUrls() const;
				// 将当前界面语言同步给服务，用于本地化插件名称/描述
				void SyncLocale();
				void SetBusy(bool busy);
				// 在 UI 线程重新计算并刷新模型（读取本地状态）
				void RefreshModelFromLocal();
				// 热重载运行时插件
				void ReloadRuntime();

			   private:
				std::unique_ptr<gdl::market::PluginMarketService> service_;
				PluginMarketModel* model_{nullptr};
				PluginMarketFilterProxy* filter_proxy_{nullptr};
				std::string plugins_dir_;
				std::string data_dir_;
				std::atomic<bool> busy_{false};
			};

			void RegisterTypes(QQmlEngine* engine);

		}  // namespace market
	}  // namespace ui
}  // namespace gdl
