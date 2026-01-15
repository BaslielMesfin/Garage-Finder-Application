# Software Requirements Specification (SRS)
## GarageFinder Mobile Application

**Version:** 1.0  
**Date:** January 2026  
**Platform:** Android (Flutter)

---

## 1. Introduction

### 1.1 Purpose
This document specifies the software requirements for GarageFinder, a mobile application that helps drivers locate nearby vehicle repair services during breakdowns.

### 1.2 Scope
GarageFinder is a location-based mobile application that connects drivers with garages and mechanic services. The app provides real-time garage discovery, contact options, navigation assistance, and user ratings.

### 1.3 Definitions
- **User**: A registered driver using the application
- **Garage**: A vehicle repair service provider listed in the system
- **Rating**: A 1-5 star score given by users to garages

---

## 2. System Overview

GarageFinder enables users to:
- Find nearby garages based on GPS location
- View garage details including services, contact info, and ratings
- Get driving directions to selected garages
- Save favorite garages for quick access
- Rate garages based on their experience
- Access car maintenance tips

---

## 3. Functional Requirements

### 3.1 User Authentication
| ID | Requirement |
|----|-------------|
| FR-1.1 | System shall allow user registration with email and password |
| FR-1.2 | System shall allow user login with email and password |
| FR-1.3 | System shall allow Google Sign-In authentication |
| FR-1.4 | System shall allow user logout |
| FR-1.5 | System shall persist user session across app restarts |

### 3.2 Location Services
| ID | Requirement |
|----|-------------|
| FR-2.1 | System shall request location permissions from user |
| FR-2.2 | System shall display user's current location on map |
| FR-2.3 | System shall calculate distance from user to each garage |
| FR-2.4 | System shall sort garages by proximity |

### 3.3 Garage Discovery
| ID | Requirement |
|----|-------------|
| FR-3.1 | System shall display nearby garages on interactive map |
| FR-3.2 | System shall display garage cards with name, rating, and distance |
| FR-3.3 | System shall allow searching garages by name or service |
| FR-3.4 | System shall display garage details including services, address, and phone |

### 3.4 Communication
| ID | Requirement |
|----|-------------|
| FR-4.1 | System shall allow direct phone calls to garages |
| FR-4.2 | System shall open Google Maps with driving directions to garage |

### 3.5 Favorites
| ID | Requirement |
|----|-------------|
| FR-5.1 | System shall allow authenticated users to save garages as favorites |
| FR-5.2 | System shall display list of favorite garages |
| FR-5.3 | System shall allow removing garages from favorites |

### 3.6 Ratings
| ID | Requirement |
|----|-------------|
| FR-6.1 | System shall allow authenticated users to rate garages (1-5 stars) |
| FR-6.2 | System shall enforce one rating per user per garage |
| FR-6.3 | System shall calculate and display average rating for each garage |
| FR-6.4 | System shall display list of users who rated each garage |

### 3.7 Car Tips
| ID | Requirement |
|----|-------------|
| FR-7.1 | System shall display categorized car maintenance tips |
| FR-7.2 | System shall provide expandable cards with symptoms, solutions, and prevention |
| FR-7.3 | System shall indicate urgency level for each tip |

### 3.8 User Profile
| ID | Requirement |
|----|-------------|
| FR-8.1 | System shall display user profile information |
| FR-8.2 | System shall allow editing name, phone, and location |
| FR-8.3 | System shall allow setting profile picture from device |
| FR-8.4 | System shall provide dark mode toggle |

---

## 4. Non-Functional Requirements

### 4.1 Performance
| ID | Requirement |
|----|-------------|
| NFR-1.1 | App shall load garage list within 3 seconds |
| NFR-1.2 | Location updates shall occur within 5 seconds of movement |
| NFR-1.3 | Map shall render smoothly at 30+ FPS |

### 4.2 Usability
| ID | Requirement |
|----|-------------|
| NFR-2.1 | App shall support light and dark themes |
| NFR-2.2 | Navigation between screens shall be intuitive via bottom nav bar |
| NFR-2.3 | All interactive elements shall provide visual feedback |

### 4.3 Security
| ID | Requirement |
|----|-------------|
| NFR-3.1 | User passwords shall be handled by Firebase Authentication |
| NFR-3.2 | User data shall be stored securely in Firebase Firestore |
| NFR-3.3 | Location data shall only be accessed with user permission |

### 4.4 Reliability
| ID | Requirement |
|----|-------------|
| NFR-4.1 | App shall handle network errors gracefully with user feedback |
| NFR-4.2 | App shall persist favorites and preferences locally |
| NFR-4.3 | App shall display cached data when offline |

---

## 5. External Interfaces

### 5.1 User Interface
- Bottom navigation with 5 tabs: Home, Search, Favorites, Tips, Profile
- Interactive OpenStreetMap for garage locations
- Card-based layout for garage listings
- Material Design components

### 5.2 External Services
| Service | Purpose |
|---------|---------|
| Firebase Authentication | User sign-up, sign-in, session management |
| Firebase Firestore | Database for garages, users, ratings |
| OpenStreetMap | Interactive map display |
| Google Maps | External navigation and directions |
| Geolocator | Device GPS location access |

---

## 6. System Architecture

```
┌─────────────────────────────────────────────┐
│              Flutter Application            │
├─────────────────────────────────────────────┤
│  Screens  │  Widgets  │  Providers (State)  │
├─────────────────────────────────────────────┤
│           Services Layer                    │
│  (Auth, Firestore, Location, Storage)       │
├─────────────────────────────────────────────┤
│           Firebase Backend                  │
│  (Authentication + Firestore Database)      │
└─────────────────────────────────────────────┘
```

---

## 7. Data Models

### User
- uid, email, name, phone, location, photoUrl, favoriteGarageIds[]

### Garage
- id, name, imageUrl, rating, ratingCount, latitude, longitude, services[], phone, address

### Rating
- id, garageId, userId, userName, stars, createdAt

---

## 8. Appendix

### 8.1 Technology Stack
- **Framework**: Flutter 3.x
- **Language**: Dart
- **Backend**: Firebase (Auth + Firestore)
- **Maps**: flutter_map with OpenStreetMap
- **State Management**: Provider
- **Navigation**: Google Maps (external app)
