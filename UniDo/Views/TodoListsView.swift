//
//  TodoListsView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListsView: View {
  @Environment(TodoStore.self) var todoStore
  @Environment(AuthService.self) var authService
  
  @State private var showingCreateList = false
  @State private var newListName = ""
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(todoStore.lists) { list in
          NavigationLink(destination: TodoListDetailView(list: list)) {
            VStack(alignment: .leading) {
              Text(list.name)
                .font(.headline)
              if list.isShared {
                Text("Shared")
                  .font(.caption)
                  .foregroundColor(.blue)
              }
            }
          }
        }
        .onDelete { indexSet in
          indexSet.forEach { index in
            todoStore.deleteList(todoStore.lists[index])
          }
        }
      }
      .navigationTitle("Todo Lists")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Add List") {
            showingCreateList = true
          }
        }
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Logout") {
            authService.logout()
          }
        }
      }
      .alert("New List", isPresented: $showingCreateList) {
        TextField("List name", text: $newListName)
        Button("Create") {
          todoStore.createList(name: newListName)
          newListName = ""
        }
        Button("Cancel", role: .cancel) {
          newListName = ""
        }
      }
    }
  }
}
