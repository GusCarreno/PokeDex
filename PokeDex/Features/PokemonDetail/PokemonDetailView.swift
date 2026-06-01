import SwiftUI
import Charts

/// Detalle de un Pokémon: imagen grande, tipos, medidas, habilidades y stats.
struct PokemonDetailView: View {
    @State private var viewModel: PokemonDetailViewModel

    init(viewModel: PokemonDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .navigationTitle(viewModel.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.toggleFavorite()
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(viewModel.isFavorite ? .red : .secondary)
                    }
                    .accessibilityLabel(viewModel.isFavorite ? "Quitar de favoritos" : "Agregar a favoritos")
                }
            }
            .task { await viewModel.onAppear() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        case .error(let message):
            ContentUnavailableView {
                Label("No se pudo cargar", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Reintentar") { Task { await viewModel.load() } }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded(let detail):
            detailBody(detail)
        }
    }

    private func detailBody(_ detail: PokemonDetail) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                CachedAsyncImage(url: detail.imageURL)
                    .frame(height: 240)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                VStack(spacing: 6) {
                    Text(detail.formattedNumber)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        ForEach(detail.types) { PokemonTypeBadge(type: $0) }
                    }
                }

                measures(detail)

                if !detail.abilities.isEmpty {
                    section("Habilidades") {
                        Text(detail.abilities.map { $0.capitalized }.joined(separator: ", "))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }

                if !detail.stats.isEmpty {
                    section("Estadísticas base") {
                        statsChart(detail.stats)
                    }
                }

                if !viewModel.evolution.isEmpty {
                    section("Cadena evolutiva") {
                        evolutionRow(viewModel.evolution)
                    }
                }
            }
            .padding()
        }
    }

    /// Gráfico de barras horizontales de las estadísticas base (Swift Charts).
    private func statsChart(_ stats: [PokemonStat]) -> some View {
        Chart(stats) { stat in
            BarMark(
                x: .value("Valor", stat.value),
                y: .value("Stat", stat.displayName)
            )
            .foregroundStyle(.tint)
            .annotation(position: .trailing) {
                Text("\(stat.value)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .chartXScale(domain: 0...255)
        .chartXAxis(.hidden)
        .frame(height: CGFloat(stats.count) * 34)
    }

    /// Etapas de evolución; cada una navega a su propio detalle.
    private func evolutionRow(_ stages: [EvolutionStage]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(stages.enumerated()), id: \.element.id) { index, stage in
                    if index > 0 {
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                    }
                    NavigationLink(value: Route.pokemonDetail(id: stage.id, name: stage.name)) {
                        VStack(spacing: 4) {
                            CachedAsyncImage(url: stage.imageURL)
                                .frame(width: 72, height: 72)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                            Text(stage.displayName)
                                .font(.caption)
                                .foregroundStyle(stage.id == viewModel.id ? Color.accentColor : .primary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func measures(_ detail: PokemonDetail) -> some View {
        HStack(spacing: 32) {
            labeled("Altura", detail.formattedHeight)
            labeled("Peso", detail.formattedWeight)
            if let exp = detail.baseExperience {
                labeled("Exp. base", "\(exp)")
            }
        }
    }

    private func labeled(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.headline)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.title3.bold())
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
