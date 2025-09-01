//
//  ContentView.swift
//  apiDeneme
//
//  Created by Hümeyra SAYIM on 10/16/23.
//

import SwiftUI

struct ContentView: View {
    @State private var user: githubApi?
    var body: some View {
        
        VStack(spacing: 20) {
            
            AsyncImage(url: URL(string: user?.avatarUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(Circle())
            } placeholder: {
                Circle()
                    .foregroundColor(.secondary)
                    .padding(.all)
            }
            .frame(width: 150)

            
            
            
            Text(user?.login ?? "Username")
                .bold()
            
            Text(user?.bio ?? "bio")
            
            Spacer()
            
        }
        .padding()
        .frame(maxWidth: .infinity)
        .frame(maxHeight: .infinity)
        
        //handling errors
        .task {
            do {
                user = try await getUser()
            } catch GHError.invalidData {
                print("invalid data")
            }catch GHError.invalidResponse {
                print("invalid response")
            }catch GHError.invalidUrl {
                print("invalid URL")
            }catch  {
                print("unexpected error")
            }
        }
    }
    
    func getUser() async throws -> githubApi{
        let endpoint =  "https://api.github.com/users/humeyrasaym"
        // stringi url e cevirdim cunku data response daki datayi endpointten cekemezdim URL yapisi istiyor ama endpoint string idi
        
        guard let url = URL(string: endpoint) else { throw GHError.invalidUrl }
        
        let (data,response) = try await URLSession.shared.data(from: url)
        
        //status code 200u kontrol ediyorum oksa devam degilse custom error
        guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
            throw GHError.invalidResponse
        }
        
        do {
            //convert the snakeCase into the camelCase
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(githubApi.self, from: data)
        } catch {
            throw GHError.invalidData
        }
        
    }
    
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

struct githubApi: Codable{
    let avatarUrl: String
    let bio: String
    let login: String
}
// custom error olusturdum, ismi error veremem zaten kutuphanede error var o yuzden custom error ismi verdim. ve farkli durumlar icin farkli caseler olusturarak istedigim eyrde cagirabilirim.
enum GHError: Error {
    case invalidUrl
    case invalidResponse
    case invalidData
}
