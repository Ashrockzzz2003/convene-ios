//
//  RequestCabSheet.swift
//  convene
//
//  Bottom sheet wrapper for the cab booking form.
//

import SwiftUI

struct RequestCabSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onSubmitted: () -> Void = {}

    var body: some View {
        NavigationStack {
            RequestCabView {
                onSubmitted()
                dismiss()
            }
            .navigationTitle("Book a cab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Color.conveneAccent)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.xl)
    }
}

#Preview {
    RequestCabSheet()
        .environment(AppState())
}
