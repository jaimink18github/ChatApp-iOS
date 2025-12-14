//
//  NetworkStatusBanner.swift
//  ChatApplication
//
//  Created on 13/12/2024.
//

import SwiftUI

struct NetworkStatusBanner: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .resizable()
                .scaledToFit()
                .foregroundColor(.white)
                .frame(width: 25,height: 25)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("No Internet Connection")
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                Text("You are currently offline. Messages will be queued.")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.9))
            }
            
            Spacer()
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(Color.gray.opacity(0.8))
    }
}

#Preview {
    NetworkStatusBanner()
        .padding()
}
