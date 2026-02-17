# Feature Dependency Graph

This graph illustrates the relationships and dependencies between different modules in the Veda Scholars system.

```mermaid
graph TD
    %% Nodes
    Auth[Authentication]
    User[User Profile]
    Uni[University Management]
    App[Application System]
    Notif[Notifications]
    Supp[Support Chat]
    Pay[Payments]
    Sub[Subscription]
    Admin[Admin Dashboard]
    
    %% Relationships
    Auth --> User
    User --> App
    User --> Sub
    User --> Pay
    
    Uni --> App
    
    App --> Notif
    App --> Pay
    
    Sub --> Uni
    Sub --> Supp
    
    Supp --> User
    Supp --> Admin
    
    Admin --> User
    Admin --> Uni
    Admin --> App
    
    %% Core Dependencies
    subgraph Core Services
        API[ApiClient]
        Socket[SocketService]
        Storage[SecureStorage]
    end
    
    Auth -.-> API
    Auth -.-> Storage
    
    Supp -.-> Socket
    Notif -.-> Socket
    
    App -.-> API
    Uni -.-> API
```

## Dependency Explanation

1.  **Authentication** is the root dependency. Most features require a valid User/Token.
2.  **User Profile** drives Subscriptions and Applications.
3.  **Applications** link Users to Universities and trigger Notifications/Payments.
4.  **Support** is a standalone feature but relies heavily on User identity and Admin interaction.
5.  **Core Services** (API, Socket, Storage) are ubiquitous dependencies across all features.
