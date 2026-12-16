import SwiftUI

/// Tick box used for consent. Never pre-ticked.
struct ConsentCheck: View {
    @Binding var isOn: Bool
    let text: String
    var error = false
    @Environment(\.palette) private var c

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(isOn ? c.ink : c.oat)
                    RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(error ? c.alert : isOn ? c.ink : c.inkMuted, lineWidth: 1.5)
                    if isOn { TIcon(Icons.check, size: 16, color: c.onInk) }
                }
                .frame(width: 26, height: 26)
                T(text, .bodySm).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(c.sand, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
        .buttonStyle(PressScale(scale: 0.98))
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityLabel(text)
        .accessibilityValue(isOn ? "Ticked" : "Not ticked")
        .accessibilityAddTraits(.isToggle)
        .accessibilityIdentifier("consent.check")
    }
}

/// Privacy policy and terms, side by side under anything that asks for agreement.
struct LegalLinks: View {
    @Environment(\.openURL) private var openURL
    var body: some View {
        FlowLayout(spacing: 4) {
            TButton("Privacy Policy", kind: .text) { openURL(Links.privacy) }
            TButton("Terms of Use", kind: .text) { openURL(Links.terms) }
        }
    }
}

/// Shown to a signed-in account before anything is uploaded: either its owner hasn't agreed to the
/// backup yet, or the logs on this phone belong to another account.
struct ConsentView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var c
    @State private var agreed = false
    @State private var busy = false
    @State private var deleting = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Mascot(.warm, size: 72).padding(.top, 24)
                if model.cloud == .otherOwner { otherOwner } else { consent }
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
            .frame(maxWidth: 600).frame(maxWidth: .infinity)
        }
        .background(c.cream.ignoresSafeArea())
        .sheet(isPresented: $deleting) { DeleteAccountSheet().presentationDetents([.medium, .large]) }
    }

    @ViewBuilder private var consent: some View {
        T("Before we back anything up", .display).padding(.top, 14).accessibilityAddTraits(.isHeader)
        T("Your account keeps a private copy of your logs so you can restore them on another phone. That's health information, so we need your permission first.", .body, c.inkMuted)
            .padding(.top, 10).padding(.bottom, 18)
        ConsentCheck(isOn: $agreed, text: ConsentService.healthText)
        T("You can withdraw your consent at any time by deleting your account, which also deletes your backup.", .caption, c.inkMuted).padding(.top, 10)
        LegalLinks()
        TButton("Agree and continue", loading: busy, enabled: agreed, fullWidth: true) {
            busy = true
            Task { await model.acceptConsent(); busy = false }
        }
        .padding(.top, 14)
        TButton("I don't agree, sign me out", kind: .quiet, fullWidth: true) { Task { _ = await model.signOut(erase: false) } }.padding(.top, 10)
        TButton("Delete my account", kind: .text, fullWidth: true) { deleting = true }.padding(.top, 4)
        T("Signing out keeps everything you've logged on this phone.", .caption, c.inkFaint).padding(.top, 6)
    }

    @ViewBuilder private var otherOwner: some View {
        T("These logs belong to another account", .display).padding(.top, 14).accessibilityAddTraits(.isHeader)
        T("Someone else's account was used on this phone, and their logs are still here. Tuulit never mixes two people's logs.", .body, c.inkMuted)
            .padding(.top, 10).padding(.bottom, 18)
        TButton("Sign out and keep them", loading: busy, fullWidth: true) { Task { _ = await model.signOut(erase: false) } }
        TButton("Erase them and use my account", kind: .danger, fullWidth: true) {
            busy = true
            Task { await model.eraseOtherOwnerAndContinue(); busy = false }
        }
        .padding(.top, 10)
        T("Erasing removes the other account's logs from this phone. If they were backed up, the backup isn't affected.", .caption, c.inkFaint).padding(.top, 10)
    }
}
