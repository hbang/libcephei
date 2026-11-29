@import Foundation;
@import os.log;
#import <libgen.h>
#import <sandbox.h>
#import "../main/HBPreferencesCommon.h"

// <libbsm.h>
extern pid_t audit_token_to_pid(audit_token_t token);

%hookf(int, sandbox_check_by_audit_token, audit_token_t auditToken, const char *operation, enum sandbox_filter_type type, ...) {
	// On ne touche QUE aux vérifications de domaine de préférences, et rien d'autre
	if (operation != NULL && type == SANDBOX_FILTER_PREFERENCE_DOMAIN &&
		(strcmp(operation, "user-preference-read") == 0 || strcmp(operation, "user-preference-write") == 0)) {

		va_list args;
		va_start(args, type);
		const char *domain = va_arg(args, const char *);
		const void *arg2   = va_arg(args, void *);
		const void *arg3   = va_arg(args, void *);
		const void *arg4   = va_arg(args, void *);
		const void *arg5   = va_arg(args, void *);
		const void *arg6   = va_arg(args, void *);
		const void *arg7   = va_arg(args, void *);
		const void *arg8   = va_arg(args, void *);
		const void *arg9   = va_arg(args, void *);
		const void *arg10  = va_arg(args, void *);
		va_end(args);

		if (domain != NULL &&
			strcmp(domain, [(__bridge NSString *)kCFPreferencesAnyApplication UTF8String]) != 0 &&
			isIdentifierPermitted([NSString stringWithUTF8String:domain])) {
			int realResult = %orig(auditToken, operation, type | SANDBOX_CHECK_NO_REPORT, domain, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10);
			if (realResult != 0) {
				pid_t pid = audit_token_to_pid(auditToken);
				os_log(OS_LOG_DEFAULT, "Allowing %{public}s for identifier %{public}s in pid %{public}i", operation, domain, pid);
			}
			return 0;
		}

		return %orig(auditToken, operation, type, domain, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10);
	}

	// Tout le reste passe tel quel
	va_list args;
	va_start(args, type);
	const void *a1 = va_arg(args, void *);
	const void *a2 = va_arg(args, void *);
	const void *a3 = va_arg(args, void *);
	const void *a4 = va_arg(args, void *);
	const void *a5 = va_arg(args, void *);
	const void *a6 = va_arg(args, void *);
	const void *a7 = va_arg(args, void *);
	const void *a8 = va_arg(args, void *);
	const void *a9 = va_arg(args, void *);
	const void *a10 = va_arg(args, void *);
	va_end(args);
	return %orig(auditToken, operation, type, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10);
}