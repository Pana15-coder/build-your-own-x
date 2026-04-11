//
//  OnboardingView.swift
//  RemindMe
//

import SwiftUI

/// First-run walkthrough. Keeps pages short and the copy warm.
/// The last page asks for notification permission in context, which
/// yields a much higher grant rate than a cold system prompt.
struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var page: Int = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "brain.head.profile",
            title: "Made for ADHD brains",
            body: "Remind Me won't quietly fade into the background. It's designed to catch thoughts fast and nudge you until you're done."
        ),
        OnboardingPage(
            icon: "bell.and.waves.left.and.right.fill",
            title: "Nudges, not notifications",
            body: "Pick how persistent each reminder should be. Gentle taps or don't-let-me-forget mode — your call."
        ),
        OnboardingPage(
            icon: "pencil.and.scribble",
            title: "Brain Dump when it counts",
            body: "Every tab has a big + button. Catch the thought first, decide later. No forms, no shame."
        ),
        OnboardingPage(
            icon: "timer",
            title: "Focus with you",
            body: "A one-tap timer and body-doubling mode for when the first step feels impossible."
        ),
        OnboardingPage(
            icon: "bell.badge.fill",
            title: "One last thing",
            body: "We need notification permission for nudges to actually work. You can change this later in Settings.",
            isPermission: true
        )
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.accent.opacity(0.5), Theme.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { idx, p in
                        pageView(p)
                            .tag(idx)
                            .padding(.horizontal, 32)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page dots
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Circle()
                            .fill(i == page ? Color.white : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 24)

                // Action button
                Button(action: next) {
                    Text(page == pages.count - 1 ? "Allow notifications & start" : "Next")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Theme.accent)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 32)

                Button("Skip") {
                    finish(requestPermission: false)
                }
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
        }
    }

    private func pageView(_ p: OnboardingPage) -> some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: p.icon)
                .font(.system(size: 92, weight: .regular))
                .foregroundStyle(.white)
                .shadow(color: Theme.accent.opacity(0.6), radius: 24)
                .accessibilityHidden(true)
            Text(p.title)
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(p.body)
                .font(.system(size: 17))
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
            Spacer()
        }
    }

    private func next() {
        HapticManager.light()
        if page < pages.count - 1 {
            withAnimation { page += 1 }
        } else {
            finish(requestPermission: true)
        }
    }

    private func finish(requestPermission: Bool) {
        if requestPermission {
            NotificationManager.shared.requestAuthorization()
        }
        UserDefaults.standard.set(true, forKey: "remindme.onboarded")
        HapticManager.success()
        withAnimation { isPresented = false }
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let body: String
    var isPermission: Bool = false
}

#Preview {
    OnboardingView(isPresented: .constant(true))
        .preferredColorScheme(.dark)
}
