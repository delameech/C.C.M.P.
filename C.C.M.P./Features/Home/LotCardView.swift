import SwiftUI

struct LotCardView: View {
    let lot: Lot
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            AsyncImage(url: URL(string: lot.photos.first ?? "")) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.earthBrown.opacity(0.2))
                        .overlay(
                            ProgressView()
                        )
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(Color.earthBrown.opacity(0.2))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.textTertiary)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            .frame(height: 200)
            .clipped()
            
            // Content
            VStack(alignment: .leading, spacing: 12) {
                // Title & Variety
                VStack(alignment: .leading, spacing: 4) {
                    Text(lot.title)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                    
                    Text(lot.variety)
                        .font(.bodySmall)
                        .foregroundColor(.secondaryAccent)
                }
                
                // Region & Harvest
                HStack {
                    Label(lot.region ?? "Region TBD", systemImage: "location.fill")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Spacer()
                    
                    Label(lot.harvestWindowDisplay, systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                // Quantity Band
                if let quantity = lot.quantityBand {
                    Text(quantity)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.tomatoRed)
                        .cornerRadius(4)
                }
                
                // Tasting Notes Preview
                if let notes = lot.tastingNotes {
                    Text(notes)
                        .font(.bodySmall)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }
            }
            .padding(16)
        }
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    LotCardView(lot: Lot(
        id: UUID(),
        growerId: UUID(),
        title: "Black Krim - Alpine Harvest",
        variety: "Black Krim",
        quantityBand: "Small Batch (10-15 lbs)",
        harvestWindow: nil,
        tastingNotes: "Deep, smoky flavor with subtle sweetness. High-altitude sun creates concentrated sugars.",
        priceVisibility: "verified_only",
        region: "CO - Rockies",
        photos: ["https://placehold.co/600x400"],
        status: .approved,
        createdAt: Date(),
        updatedAt: Date()
    ))
    .padding()
}
