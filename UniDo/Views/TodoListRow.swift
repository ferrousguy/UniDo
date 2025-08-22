//
//  TodoListRow.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListRow: View {
  let list: TodoList
  
  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(list.name)
        .font(.headline)
      
      HStack {
        if list.isShared {
          Label("Shared", systemImage: "person.2.fill")
            .font(.caption)
            .foregroundColor(.blue)
        }
        
        Text("\(list.todos.count) items")
          .font(.caption)
          .foregroundColor(.secondary)
        
        if list.todos.filter({ $0.isCompleted }).count > 0 {
          Text("• \(list.todos.filter({ $0.isCompleted }).count) completed")
            .font(.caption)
            .foregroundColor(.green)
        }
      }
    }
    .padding(.vertical, 2)
  }
}
