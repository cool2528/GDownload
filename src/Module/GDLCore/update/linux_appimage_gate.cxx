#include "linux_appimage_gate.h"

#include "update_package_verifier.h"
#include "update_rollback_store.h"
#include "prepared_appimage.h"
#include <algorithm>

namespace gdl::update {
	LinuxAppImageGate::LinuxAppImageGate(const ILinuxAppImageVerifier& verifier,
		ILinuxAppImageLauncher& launcher, IUpdateRollbackStore& rollback_store, bool require_signature)
		: verifier_(verifier), launcher_(launcher), rollback_store_(rollback_store),
		  require_signature_(require_signature) {}

	InstallationResult LinuxAppImageGate::Apply(const std::filesystem::path& package,
		std::int64_t expected_size, const std::string& expected_sha256, std::uint64_t release_id) const {
		const auto lease = rollback_store_.AcquireInstallationLease();
		if (!lease.ok) return {InstallationStatus::kPersistenceFailed, 0, lease.error};
		struct LeaseGuard { IUpdateRollbackStore& store; ~LeaseGuard() { store.ReleaseInstallationLease(); } } guard{rollback_store_};
		const auto initial = rollback_store_.HighestReleaseId();
		if (!initial.ok) return {InstallationStatus::kRollbackStateFailed, 0, initial.error};
		if (release_id <= initial.value)
			return {InstallationStatus::kRollbackRejected, 0, "update release rollback rejected"};
		const auto package_result = VerifyUpdatePackage(package, expected_size, expected_sha256);
		if (!package_result.ok) return {InstallationStatus::kVerificationFailed, 0, package_result.error};
		const auto prepared = CapturePreparedAppImage(package);
		if (!prepared) return {InstallationStatus::kVerificationFailed, 0, "failed to inspect staged AppImage"};
		switch (verifier_.Verify(package)) {
			case AppImageSignatureState::kPassed: break;
			case AppImageSignatureState::kUnsigned:
				if (require_signature_)
					return {InstallationStatus::kVerificationFailed, 0, "unsigned AppImage rejected"};
				break;
			case AppImageSignatureState::kInvalid:
			case AppImageSignatureState::kKeyChanged:
				return {InstallationStatus::kVerificationFailed, 0, "AppImage signature rejected"};
		}
		if (!PreparedAppImageUnchanged(*prepared))
			return {InstallationStatus::kVerificationFailed, 0, "staged AppImage changed after verification"};
		// 必须先落盘再 Launch：AppImage 启动器交接后本进程可能被新进程取代，
		// Launch 之后的代码不保证执行；先落盘是防回滚的必要顺序（与 InstallationGate
		// 的“等安装器完成后再落盘”不同，差异源于交接语义，见其注释）。Launch 返回失败
		// 时恢复落盘前的值；进程在落盘与 Launch 之间被杀的窗口内，该 release_id 会被
		// 视为已安装而拒绝重装——以防回滚优先于可用性，属刻意取舍（测试锁定此语义）。
		const auto latest = rollback_store_.HighestReleaseId();
		if (!latest.ok) return {InstallationStatus::kRollbackStateFailed, 0, latest.error};
		const auto persisted = rollback_store_.PersistHighestReleaseId(std::max(latest.value, release_id));
		if (!persisted.ok) return {InstallationStatus::kPersistenceFailed, 0, persisted.error};
		auto result = launcher_.Launch(package);
		if (!result.Succeeded()) {
			const auto restored = rollback_store_.RestoreHighestReleaseId(latest.value);
			if (!restored.ok)
				return {InstallationStatus::kPersistenceFailed, result.exit_code,
					"AppImage launch failed and rollback restoration failed: " + restored.error};
			return result;
		}
		return result;
	}
}  // namespace gdl::update
