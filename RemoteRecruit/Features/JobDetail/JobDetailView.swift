//
//  JobDetailView.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import SwiftUI

/// The job detail screen
struct JobDetailView: View {
    @ObservedObject var viewModel: JobDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                Divider()
                section(title: "Overview") {
                    metaRow(icon: "mappin.and.ellipse", label: "Location", value: viewModel.location)
                    metaRow(icon: "banknote", label: "Salary", value: viewModel.salaryText)
                }
                section(title: "Job Description") {
                    Text(viewModel.description)
                        .font(.body)
                        .foregroundStyle(.primary)
                }
                section(title: "About \(viewModel.companyName)") {
                    Text(viewModel.companyAbout)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.title)
                .font(.title2.bold())
            Text(viewModel.companyName)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    private func section<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func metaRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 24)
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationView {
        JobDetailView(viewModel: JobDetailViewModel(job: Job.samples[0]))
    }
}
