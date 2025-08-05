# FixMate App UI Blueprint

## Overview

This blueprint outlines the user interface design and development plan for "FixMate," a mobile service booking platform. The application provides a seamless experience for users to find, book, and manage services like electrical, plumbing, AC repair, and mechanic services.

## Style, Design, and Features

*   **Design Principles:** Modern, clean, and intuitive design focusing on ease of use and visual appeal. Follows platform-specific design guidelines (Material Design for Android, Cupertino for iOS).
*   **Color Palette:** A vibrant and professional color scheme that is easily adaptable for both light and dark modes.
*   **Typography:** Clear and readable fonts with a hierarchy that distinguishes different types of information.
*   **Iconography:** Simple, recognizable icons representing different service categories and actions.
*   **Responsiveness:** The UI will be designed to adapt gracefully to various screen sizes and orientations on both phones and tablets.
*   **Dark Mode:** Full support for a dark theme, enhancing user experience in low-light environments and providing a visually distinct alternative.
*   **Animations & Transitions:** Subtle and smooth animations for screen transitions and element interactions to provide a polished feel.
*   **Key Features:**
    *   **Authentication:** Secure login and sign-up using email and OTP verification.
    *   **Service Discovery:** A clear and visually appealing home screen showcasing available service categories.
    *   **Service Details:** Comprehensive information about each service, including description, pricing, and provider ratings.
    *   **Booking & Scheduling:** An integrated calendar for selecting service dates and times.
    *   **Real-time Communication:** A chat interface to communicate directly with the service provider.
    *   **Booking Status Tracking:** A clear visual representation of the booking progress (Requested, In Progress, Completed).
    *   **User Profile:** A dedicated section for users to manage their information and view past booking history.
    *   **Floating 3D Logo:** A dynamic and visually engaging 3D logo on the welcome screen.

## Plan and Step-by-Step Implementation

1.  **Project Setup and Theming:**
    *   Initialize a new Flutter project.
    *   Set up project structure with dedicated folders for screens, widgets, models, services, etc.
    *   Implement a theme provider (e.g., using `Provider`) to manage light and dark themes.
    *   Define `ThemeData` for both light and dark modes, including color schemes, typography, and other visual properties.
    *   Integrate a typography package (e.g., `google_fonts`) for consistent font usage.

2.  **Authentication Flow (Welcome, Login, Sign-up):**
    *   Design and implement the welcome screen with a placeholder for the floating 3D logo.
    *   Create the login screen with email input and a "Send OTP" button.
    *   Develop the OTP verification screen.
    *   Design the sign-up screen for new user registration (email, name, phone, etc.).
    *   Implement basic input validation.
    *   Set up navigation between these screens.

3.  **Home Screen - Service Discovery:**
    *   Design and implement the home screen layout.
    *   Create visually appealing icons or cards for each service category (Electrician, Plumber, AC Repair, Mechanic).
    *   Implement tap gestures on service icons to navigate to the service details page.
    *   Add a prominent title and potentially a search bar.

4.  **Service Details Page:**
    *   Design and implement the service details screen layout.
    *   Display the service name, description, base price, and estimated duration.
    *   Include a section to display provider ratings and reviews.
    *   Add a clear "Book Now" button.

5.  **Calendar and Scheduling Screen:**
    *   Integrate a calendar widget to allow users to select a desired date.
    *   Implement a time slot selection mechanism for the chosen date.
    *   Provide options to add notes or specific instructions for the provider.

6.  **Real-time Chat Screen:**
    *   Design and implement the chat interface with a message list and an input field.
    *   Display messages with sender information and timestamps.
    *   Include a send button.

7.  **Booking Status Tracker:**
    *   Design a visual representation of the booking status (e.g., a timeline or progress indicator).
    *   Clearly display the current status (Requested, In Progress, Completed).
    *   Potentially include relevant booking details on this screen.

8.  **User Profile and Past Bookings:**
    *   Design and implement the user profile screen.
    *   Display user information (name, email, phone, location, bio, profile picture).
    *   Include an option to edit profile information.
    *   Create a section to list past booking history with key details.

9.  **Navigation and Routing:**
    *   Implement robust navigation between all screens using a routing package (e.g., `go_router`).
    *   Define clear route paths for each screen.

10. **Responsiveness Implementation:**
    *   Utilize responsive widgets and layout techniques (e.g., `MediaQuery`, `LayoutBuilder`, `Expanded`, `Flexible`) to ensure the UI adapts to different screen sizes.
    *   Test the layout on various device emulators and simulators.

11. **Visual Refinement and Dark Mode Integration:**
    *   Refine the overall visual design, including colors, typography, spacing, and shadows, based on the design principles.
    *   Thoroughly test and adjust the UI in both light and dark modes to ensure consistency and readability.

12. **Placeholder Integration:**
    *   Replace placeholder widgets with appropriate implementations as development progresses (e.g., the 3D logo, actual data fetching).
    *   Use mock data initially to build and test the UI components.

13. **Testing and Iteration:**
    *   Conduct thorough testing of each screen and feature.
    *   Iterate on the design and implementation based on testing feedback and requirements.