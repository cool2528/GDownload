#pragma once

#include <mutex>
#include <string>

#define kDefaultRpcSecret ""
#define kEngineRpcPort "16888"
#define kAria2Response "aria2.response"
#define kAria2ActiveProgress "aria2.active.progress"
#define kAria2SyncMagnetServerList "aria2.sync.server"
#define kAria2TrackerUpdateStatus "aria2.tracker.update.status"

namespace gdl::engine::rpc_snapshot {
	// RPC 密钥快照：以引擎启动（Init）瞬间实际传给 aria2c 的密钥为准。运行期修改
	// 配置不会让各 RPC 客户端立刻各用新旧不一的密钥/端口——必须等引擎重启后统一生效。
	inline std::mutex& SecretMutex() {
		static std::mutex mutex;
		return mutex;
	}
	inline std::string& SecretSlot() {
		static std::string secret;
		return secret;
	}
	inline void SetSecret(const std::string& secret) {
		std::lock_guard lock(SecretMutex());
		SecretSlot() = secret;
	}
	inline std::string Secret() {
		std::lock_guard lock(SecretMutex());
		return SecretSlot();
	}
}  // namespace gdl::engine::rpc_snapshot
