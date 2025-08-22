//
//  User.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import Foundation

struct User: Identifiable, Codable {
  var id = UUID()
  var email: String
  var name: String
}
