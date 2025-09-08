//
//  Todo.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import Foundation

struct Todo: Identifiable, Codable, Equatable {
  var id = UUID()
  var title: String
  var isCompleted: Bool = false
  var createdAt = Date()
}
