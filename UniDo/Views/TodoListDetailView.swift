//
//  TodoListDetailView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListDetailView: View {
  let list: TodoList
  @Environment(TodoStore.self) var todoStore
  @Environment(AuthService.self) var authService
  
  @State private var newTodoTitle = ""
  @State private var showingShareSheet = false
  @State private var shareEmail = ""
  @State private var showingError = false
  
  var body: some View {
    List {
      Section("Todos") {
        ForEach(list.todos) { todo in
          HStack {
            Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
              .foregroundColor(todo.isCompleted ? .green : .gray)
              .onTapGesture {
                todoStore.toggleTodo(todo, in: list)
              }
            
            Text(todo.title)
              .strikethrough(todo.isCompleted)
              .foregroundColor(todo.isCompleted ? .gray : .primary)
          }
        }
        
        HStack {
          TextField("Add new todo", text: $newTodoTitle)
            .textFieldStyle(RoundedBorderTextFieldStyle())
          
          Button("Add") {
            if !newTodoTitle.isEmpty {
              todoStore.addTodo(to: list, title: newTodoTitle)
              newTodoTitle = ""
            }
          }
          .disabled(newTodoTitle.isEmpty)
        }
      }
      
      if list.isShared {
        Section("Shared With") {
          ForEach(list.sharedWith, id: \.self) { email in
            HStack {
              Image(systemName: "person.circle")
                .foregroundColor(.blue)
              Text(email)
            }
          }
        }
      }
    }
    .navigationTitle(list.name)
    .navigationBarTitleDisplayMode(.large)
    .toolbar {
      ToolbarItem(placement: .navigationBarTrailing) {
        Button(action: {
          showingShareSheet = true
        }) {
          Image(systemName: "square.and.arrow.up")
        }
      }
    }
    .alert("Share List", isPresented: $showingShareSheet) {
      TextField("Email address", text: $shareEmail)
        .textInputAutocapitalization(.never)
        .keyboardType(.emailAddress)
      
      Button("Share") {
        Task {
          await todoStore.shareList(list, withEmail: shareEmail)
          shareEmail = ""
        }
      }
      Button("Cancel", role: .cancel) {
        shareEmail = ""
      }
    } message: {
      Text("Enter the email address of the person you want to share this list with.")
    }
    .alert("Error", isPresented: $showingError) {
      Button("OK") { }
    } message: {
      Text(todoStore.error ?? "An error occurred")
    }
    .onReceive(todoStore.$error) { error in
      showingError = error != nil
    }
  }
}
