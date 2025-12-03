// Quick demo for reference on typed throws and typed errors 

import Foundation

struct APIProvider {
    enum NetworkError: Error {
        case encodingFailed(innerError: EncodingError)
        case decodingFailed(innerError: DecodingError)
        case invalidStatusCode(statusCode: Int)
        case requestFailed(innerError: URLError)
        case otherError(innerError: Error)
    }

    func performFetchRequest() async throws(NetworkError) -> Artwork {
        do {
            let url = URL(string: "https://collectionapi.metmuseum.org/public/collection/v1/objects/437133")!
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let statusCode = (response as? HTTPURLResponse)?.statusCode else {
                throw NetworkError.invalidStatusCode(statusCode: -1)
            }

            guard (200...299).contains(statusCode) else {
                throw NetworkError.invalidStatusCode(statusCode: statusCode)
            }

            let decodedResponse = try JSONDecoder().decode(Artwork.self, from: data)
            return decodedResponse
        } catch let error as DecodingError {
            throw .decodingFailed(innerError: error)
        } catch let error as EncodingError {
            throw .encodingFailed(innerError: error)
        } catch let error as URLError {
            throw  .requestFailed(innerError: error)
        } catch let error as NetworkError {
            throw error
        } catch {
            throw .otherError(innerError: error)
        }
    }
}

import Foundation

// MARK: - Artwork
struct Artwork: Codable {
    let objectID: Int
    let isHighlight: Bool
    let accessionNumber: String
    let accessionYear: String
    let isPublicDomain: Bool
    let primaryImage: String
    let primaryImageSmall: String
    let additionalImages: [String]
    let constituents: [Constituent]?
    let department: String
    let objectName: String
    let title: String
    let culture: String
    let period: String
    let dynasty: String
    let reign: String
    let portfolio: String
    let artistRole: String
    let artistPrefix: String
    let artistDisplayName: String
    let artistDisplayBio: String
    let artistSuffix: String
    let artistAlphaSort: String
    let artistNationality: String
    let artistBeginDate: String
    let artistEndDate: String
    let artistGender: String
    let artistWikidata_URL: String
    let artistULAN_URL: String
    let objectDate: String
    let objectBeginDate: Int
    let objectEndDate: Int
    let medium: String
    let dimensions: String
    let measurements: [Measurement]?
    let creditLine: String
    let geographyType: String
    let city: String
    let state: String
    let county: String
    let country: String
    let region: String
    let subregion: String
    let locale: String
    let locus: String
    let excavation: String
    let river: String
    let classification: String
    let rightsAndReproduction: String
    let linkResource: String
    let metadataDate: String
    let repository: String
    let objectURL: String
    let tags: [Tag]?
    let objectWikidata_URL: String
    let isTimelineWork: Bool
    let galleryNumber: String

    enum CodingKeys: String, CodingKey {
        case objectID, isHighlight, accessionNumber, accessionYear
        case isPublicDomain, primaryImage, primaryImageSmall
        case additionalImages, constituents, department, objectName
        case title, culture, period, dynasty, reign, portfolio
        case artistRole, artistPrefix, artistDisplayName, artistDisplayBio
        case artistSuffix, artistAlphaSort, artistNationality
        case artistBeginDate, artistEndDate, artistGender
        case artistWikidata_URL, artistULAN_URL, objectDate
        case objectBeginDate, objectEndDate, medium, dimensions
        case measurements, creditLine, geographyType, city, state
        case county, country, region, subregion, locale, locus
        case excavation, river, classification, rightsAndReproduction
        case linkResource, metadataDate, repository, objectURL, tags
        case objectWikidata_URL, isTimelineWork
        case galleryNumber = "GalleryNumber"
    }
}

// MARK: - Constituent
struct Constituent: Codable {
    let constituentID: Int
    let role: String
    let name: String
    let constituentULAN_URL: String
    let constituentWikidata_URL: String
    let gender: String
}

// MARK: - Measurement
struct Measurement: Codable {
    let elementName: String
    let elementDescription: String?
    let elementMeasurements: ElementMeasurements
}

// MARK: - ElementMeasurements
struct ElementMeasurements: Codable {
    let height: Double?
    let width: Double?

    enum CodingKeys: String, CodingKey {
        case height = "Height"
        case width = "Width"
    }
}

// MARK: - Tag
struct Tag: Codable {
    let term: String
    let aatURL: String
    let wikidataURL: String

    enum CodingKeys: String, CodingKey {
        case term
        case aatURL = "AAT_URL"
        case wikidataURL = "Wikidata_URL"
    }
}
