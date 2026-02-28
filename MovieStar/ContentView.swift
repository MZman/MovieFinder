import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CinemaFinderViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.cinemas.isEmpty {
                    ProgressView("Lade aktuelle Kinos...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.cinemas.isEmpty {
                    ContentUnavailableView(
                        "Keine Kinos gefunden",
                        systemImage: "film",
                        description: Text(viewModel.errorMessage ?? "Ziehe nach unten zum Aktualisieren.")
                    )
                } else {
                    List(viewModel.cinemas) { cinema in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(cinema.name)
                                .font(.headline)
                            Text(cinema.address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)

                            HStack {
                                Label(cinema.distanceText, systemImage: "location")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Link("Route", destination: cinema.mapsURL)
                                    .font(.footnote.weight(.semibold))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listStyle(.plain)
                    .refreshable {
                        viewModel.refresh()
                    }
                }
            }
            .navigationTitle("MovieStar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.refresh()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Aktualisieren")
                }
            }
        }
        .onAppear {
            viewModel.start()
        }
        .alert("Hinweis", isPresented: .constant(viewModel.errorMessage != nil), actions: {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        }, message: {
            Text(viewModel.errorMessage ?? "")
        })
    }
}
