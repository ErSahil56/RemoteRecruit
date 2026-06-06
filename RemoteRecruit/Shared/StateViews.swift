//
//  StateViews.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import SwiftUI

/// Full-screen spinner
struct LoadingView: View {
    var message: String = "Loading jobs…"

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.4)
            Text(message)
                .font(.callout)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Reusable centered placeholder for empty / error states (iOS 15 compatible).
struct PlaceholderView: View {
    let systemImage: String
    let title: String
    let message: String
    var action: (title: String, handler: () -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            if let action {
                Button(action.title, action: action.handler)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 4)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Neutral placeholder
struct EmptyStateView: View {
    var title: String = "No jobs found"
    var message: String = "There are no openings to show right now."
    var systemImage: String = "tray"

    var body: some View {
        PlaceholderView(systemImage: systemImage, title: title, message: message)
    }
}

/// Error placeholder
struct ErrorStateView: View {
    let message: String
    var retry: (() -> Void)?

    var body: some View {
        PlaceholderView(
            systemImage: "exclamationmark.triangle",
            title: "Something went wrong",
            message: message,
            action: retry.map { (title: "Try Again", handler: $0) }
        )
    }
}
