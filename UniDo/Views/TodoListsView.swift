//
//  TodoListsView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListsView: View {
  @Environment(TodoStore.self) var store
  @Environment(AuthService.self) var authService
  
  @State private var showingCreateList = false
  @State private var newListName = ""
  @State private var showingDebugPanel = false
  
  var body: some View {
    NavigationStack {
      List {
        ForEach(store.state.lists) { list in
          NavigationLink(destination: TodoListDetailView(list: list)) {
            TodoListRow(list: list)
          }
        }
        .onDelete { indexSet in
          indexSet.forEach { index in
            let list = store.state.lists[index]
            store.dispatch(.deleteList(id: list.id, userId: authService.currentUser?.id.uuidString ?? ""))
          }
        }
      }
      .navigationTitle("Todo Lists")
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Debug") {
            showingDebugPanel = true
          }
        }
        
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Add List") {
            showingCreateList = true
          }
        }
      }
      .alert("New List", isPresented: $showingCreateList) {
        TextField("List name", text: $newListName)
        
        Button("Create") {
          store.dispatch(.createList(name: newListName, userId: authService.currentUser?.id.uuidString ?? ""))
          newListName = ""
        }
        
        Button("Cancel", role: .cancel) {
          newListName = ""
        }
      }
      .sheet(isPresented: $showingDebugPanel, content: {
        DebugPanelView()
          .environment(store)
      })
      .overlay {
        if store.state.isLoading {
          ProgressView("Loading...")
            .padding()
            .background(Color.black.opacity(0.5))
            .cornerRadius(10)
        }
      }
    }
  }
}
