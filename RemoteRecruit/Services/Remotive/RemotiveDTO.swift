//
//  RemotiveDTO.swift
//  RemoteRecruit
//
//  Created by Sahil Garg on 06/06/26.
//

import Foundation

struct RemotiveResponseDTO: Decodable {
    let jobs: [RemotiveJobDTO]
}

struct RemotiveJobDTO: Decodable {
    let id: Int
    let title: String
    let companyName: String
    let companyLogo: String?
    let candidateRequiredLocation: String?
    let salary: String?
    let description: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case companyName = "company_name"
        case companyLogo = "company_logo"
        case candidateRequiredLocation = "candidate_required_location"
        case salary
        case description
    }
}
