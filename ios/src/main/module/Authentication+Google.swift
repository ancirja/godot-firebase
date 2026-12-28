//
// © 2026-present Godot Mobile Plugins (https://github.com/godot-mobile-plugins)
//

import FirebaseAuth
import Foundation
import UIKit

// MARK: - Google sign-in

extension Authentication {

	// MARK: signInWithGoogle

	@objc public func signInWithGoogle() {
		requestGoogleTokens(Operation.signInWithGoogle, .auth) { [weak self] idToken, accessToken in
			self?.authWithGoogle(idToken: idToken, accessToken: accessToken)
		}
	}

	// MARK: linkAnonymousWithGoogle

	@objc public func linkAnonymousWithGoogle() {
		guard let currentUser = auth.currentUser else {
			NSLog("[\(Self.tag)] No user signed in.")
			fail(
				Operation.linkAnonymousWithGoogle,
				.link,
				code: AuthErrorCodes.noUser,
				message: "No user signed in."
			)
			return
		}
		guard currentUser.isAnonymous else {
			NSLog("[\(Self.tag)] Current user is not anonymous (uid=\(currentUser.uid)). Cannot link.")
			fail(
				Operation.linkAnonymousWithGoogle,
				.link,
				code: AuthErrorCodes.notAnonymous,
				message: "Current user is not anonymous."
			)
			return
		}
		NSLog("[\(Self.tag)] Linking anonymous user (uid=\(currentUser.uid)) with Google.")
		requestGoogleTokens(Operation.linkAnonymousWithGoogle, .link) { [weak self] idToken, accessToken in
			self?.linkWithGoogle(idToken: idToken, accessToken: accessToken)
		}
	}
}

// MARK: - Google sign-in helpers

extension Authentication {

	private func authWithGoogle(idToken: String, accessToken: String) {
		let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
		auth.signIn(with: credential) { [weak self] result, error in
			guard let self else { return }
			if let error {
				NSLog("[\(Self.tag)] signInWithCredential:failure: \(error.localizedDescription)")
				self.fail(Operation.signInWithGoogle, .auth, error)
				return
			}
			guard let godotUser = self.getCurrentUser() else {
				NSLog("[\(Self.tag)] Authentication with Google succeeded but user is nil.")
				self.fail(
					Operation.signInWithGoogle,
					.auth,
					code: AuthErrorCodes.unknown,
					message: "Authentication with Google succeeded but user is null."
				)
				return
			}
			let uid = result?.user.uid ?? "unknown"
			NSLog("[\(Self.tag)] signInWithCredential:success -> \(uid)")
			self.emitter.emitAuthSuccess(godotUser)
		}
	}

	private func linkWithGoogle(idToken: String, accessToken: String) {
		// Google's sheet was open for a while: check the user again.
		guard let currentUser = auth.currentUser else {
			NSLog("[\(Self.tag)] No user signed in during linkWithGoogle.")
			fail(
				Operation.linkAnonymousWithGoogle,
				.link,
				code: AuthErrorCodes.noUser,
				message: "No user signed in."
			)
			return
		}
		guard currentUser.isAnonymous else {
			NSLog("[\(Self.tag)] The user is no longer anonymous during linkWithGoogle.")
			fail(
				Operation.linkAnonymousWithGoogle,
				.link,
				code: AuthErrorCodes.notAnonymous,
				message: "Current user is not anonymous."
			)
			return
		}
		let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
		currentUser.link(with: credential) { [weak self] result, error in
			guard let self else { return }
			if let error {
				NSLog("[\(Self.tag)] linkWithCredential:failure: \(error.localizedDescription)")
				self.fail(Operation.linkAnonymousWithGoogle, .link, error)
				return
			}
			guard let godotUser = self.getCurrentUser() else {
				NSLog("[\(Self.tag)] linkWithCredential succeeded but user is nil.")
				self.fail(
					Operation.linkAnonymousWithGoogle,
					.link,
					code: AuthErrorCodes.unknown,
					message: "Link succeeded but user is null."
				)
				return
			}
			let uid = result?.user.uid ?? "unknown"
			NSLog("[\(Self.tag)] linkWithCredential:success -> \(uid)")
			self.emitter.emitLinkSuccess(godotUser)
		}
	}

	// Each request carries its own operation, failure signal and continuation,
	// so a link whose sheet is still open can never turn into a sign-in, or the
	// other way round.
	private func requestGoogleTokens(
		_ operation: String,
		_ signal: FailureSignal,
		onTokens: @escaping (_ idToken: String, _ accessToken: String) -> Void
	) {
		guard let viewController else {
			NSLog("[\(Self.tag)] ViewController not set.")
			fail(
				operation,
				signal,
				code: AuthErrorCodes.notConfigured,
				message: "Google Sign-In not initialized."
			)
			return
		}
		if let problem = googleSignIn.prepareSignIn() {
			NSLog("[\(Self.tag)] Google Sign-In not configured. \(problem)")
			fail(
				operation,
				signal,
				code: AuthErrorCodes.notConfigured,
				message: "Google Sign-In not initialized."
			)
			return
		}
		googleSignIn.signIn(withPresenting: viewController) { [weak self] idToken, accessToken, error in
			guard let self else { return }
			if let error {
				NSLog("[\(Self.tag)] Google sign-in failed: \(error.localizedDescription)")
				self.fail(operation, signal, error)
				return
			}
			guard let idToken else {
				NSLog("[\(Self.tag)] Google sign-in: missing ID token.")
				self.fail(
					operation,
					signal,
					code: AuthErrorCodes.unknown,
					message: "Google Sign-In: missing ID token."
				)
				return
			}
			onTokens(idToken, accessToken)
		}
	}
}
