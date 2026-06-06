//
//  JobRowView.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import SwiftUI

struct JobRowView: View {
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(job.title)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(job.companyName)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Label(job.location, systemImage: "mappin.and.ellipse")
                    .lineLimit(1)
                Spacer(minLength: 0)
                Label(job.salary?.formatted ?? "Not disclosed", systemImage: "banknote")
                    .lineLimit(1)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        ForEach(Job.samples) { JobRowView(job: $0) }
    }
}
