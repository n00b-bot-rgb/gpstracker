import MapboxMaps
import MapboxSearch
import SwiftUI

struct PlaceSearchView: View {
    private enum SearchState {
        case idle
        case loading
        case suggestions([PlaceAutocomplete.Suggestion])
        case result(PlaceAutocomplete.Result)
        case unavailable(String)
    }

    let accessToken: String

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var searchState: SearchState = .idle
    @State private var activeRequest: UUID?
    @State private var autocomplete: PlaceAutocomplete?

    static var configuredAccessToken: String? {
        guard let token = Bundle.main.object(forInfoDictionaryKey: "MBXAccessToken") as? String,
              token.hasPrefix("pk.") else { return nil }
        return token
    }

    var body: some View {
        NavigationStack {
            searchContent
                .navigationTitle("Place search")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Address or place name")
                .onSubmit(of: .search, search)
                .onChange(of: query) {
                    activeRequest = nil
                    searchState = .idle
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }

    @ViewBuilder
    private var searchContent: some View {
        switch searchState {
        case .idle:
            ContentUnavailableView("Find a place", systemImage: "magnifyingglass")
        case .loading:
            ProgressView("Searching…")
        case .suggestions(let suggestions) where !suggestions.isEmpty:
            List(suggestions.indices, id: \.self) { index in
                let suggestion = suggestions[index]
                Button { select(suggestion) } label: {
                    VStack(alignment: .leading) {
                        Text(suggestion.name)
                        if let address = suggestion.description {
                            Text(address).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        case .suggestions:
            ContentUnavailableView.search(text: query)
        case .result(let place):
            if let coordinate = place.coordinate {
                Map(initialViewport: .camera(center: coordinate, zoom: 15)) {
                    CircleAnnotation(centerCoordinate: coordinate)
                        .circleRadius(8)
                        .circleColor(StyleColor(.systemBlue))
                        .circleStrokeWidth(2)
                        .circleStrokeColor(.white)
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(alignment: .leading) {
                        Text(place.name).font(.headline)
                        if let address = place.description {
                            Text(address).font(.subheadline)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(.regularMaterial)
                }
            } else {
                ContentUnavailableView("No map location for this result", systemImage: "mappin.slash")
            }
        case .unavailable(let message):
            ContentUnavailableView(message, systemImage: "exclamationmark.circle")
        }
    }

    private func search() {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let engine = autocomplete ?? PlaceAutocomplete(accessToken: accessToken, locationProvider: nil)
        autocomplete = engine
        performRequest(failure: "Couldn’t load suggestions", update: SearchState.suggestions) { completion in
            engine.suggestions(for: text, completion: completion)
        }
    }

    private func select(_ suggestion: PlaceAutocomplete.Suggestion) {
        guard let autocomplete else { return }
        performRequest(failure: "Couldn’t load this place", update: SearchState.result) { completion in
            autocomplete.select(suggestion: suggestion, completion: completion)
        }
    }

    private func performRequest<Value>(
        failure: String,
        update: @escaping (Value) -> SearchState,
        _ request: (@escaping (Result<Value, Error>) -> Void) -> Void
    ) {
        let requestID = UUID()
        activeRequest = requestID
        searchState = .loading
        request { result in
            DispatchQueue.main.async {
                guard activeRequest == requestID else { return }
                activeRequest = nil
                searchState = (try? result.map(update).get()) ?? .unavailable(failure)
            }
        }
    }
}
