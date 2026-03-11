import SwiftUI

struct PlantRow: View {
    
    
    let plantName: String
    
    
    var body: some View {
        HStack {
            Text("\(plantName)")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(AppColor.primaryText)
            
            Spacer()
            
         
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(AppColor.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
    }
}

