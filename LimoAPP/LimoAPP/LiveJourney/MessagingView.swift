import SwiftUI

struct MessagingView: View {
    let booking: ActiveBooking
    @StateObject private var messagingManager = MessagingManager()
    @State private var messageText = ""
    @State private var showingQuickReplies = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LuxuryGradients.blackGradient
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 16) {
                        HStack {
                            Button(action: { dismiss() }) {
                                Image(systemName: "chevron.down")
                                    .font(.title2)
                                    .foregroundColor(LuxuryColors.platinum)
                            }
                            
                            Spacer()
                            
                            // Chauffeur Info
                            VStack(spacing: 4) {
                                Text(booking.chauffeur.name)
                                    .font(LuxuryFonts.title3)
                                    .foregroundColor(LuxuryColors.platinum)
                                
                                Text("Your Professional Chauffeur")
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.gold)
                            }
                            
                            Spacer()
                            
                            // Call Button
                            Button(action: {
                                callChauffeur()
                                LuxuryHaptics.medium()
                            }) {
                                Image(systemName: "phone.fill")
                                    .font(.title3)
                                    .foregroundColor(LuxuryColors.gold)
                                    .padding(8)
                                    .background(LuxuryColors.glassBlack)
                                    .clipShape(Circle())
                            }
                        }
                        
                        // Journey Info
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Journey to")
                                    .font(LuxuryFonts.caption)
                                    .foregroundColor(LuxuryColors.silver)
                                Text(booking.destinationAddress)
                                    .font(LuxuryFonts.callout)
                                    .foregroundColor(LuxuryColors.platinum)
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            Text(booking.vehicle.model)
                                .font(LuxuryFonts.caption)
                                .foregroundColor(LuxuryColors.gold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(LuxuryColors.gold.opacity(0.2))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(
                        LuxuryGradients.premiumOverlay
                            .ignoresSafeArea(edges: .top)
                    )
                    
                    // Messages List
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(messagingManager.messages) { message in
                                    MessageBubble(message: message)
                                        .id(message.id)
                                }
                                
                                // Auto-scroll padding
                                Color.clear.frame(height: 20)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                        }
                        .onChange(of: messagingManager.messages.count) { oldValue, newValue in
                            if let lastMessage = messagingManager.messages.last {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Input Area
                    VStack(spacing: 12) {
                        // Quick Reply Suggestions
                        if showingQuickReplies {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(quickReplies, id: \.self) { reply in
                                        Button(reply) {
                                            messageText = reply
                                            showingQuickReplies = false
                                        }
                                        .font(LuxuryFonts.caption)
                                        .foregroundColor(LuxuryColors.platinum)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(LuxuryColors.glassBlack)
                                        .cornerRadius(16)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        
                        // Message Input
                        HStack(spacing: 12) {
                            // Quick Replies Toggle
                            Button(action: {
                                showingQuickReplies.toggle()
                                LuxuryHaptics.light()
                            }) {
                                Image(systemName: showingQuickReplies ? "chevron.down" : "ellipsis")
                                    .font(.title3)
                                    .foregroundColor(LuxuryColors.gold)
                                    .padding(10)
                                    .background(LuxuryColors.glassBlack)
                                    .clipShape(Circle())
                            }
                            
                            // Text Input
                            TextField("Message your chauffeur...", text: $messageText, axis: .vertical)
                                .font(LuxuryFonts.body)
                                .foregroundColor(LuxuryColors.platinum)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(LuxuryColors.glassBlack)
                                .cornerRadius(20)
                                .lineLimit(1...4)
                            
                            // Send Button
                            Button(action: sendMessage) {
                                Image(systemName: messageText.isEmpty ? "paperplane" : "paperplane.fill")
                                    .font(.title3)
                                    .foregroundColor(messageText.isEmpty ? LuxuryColors.silver : LuxuryColors.gold)
                                    .padding(10)
                                    .background(messageText.isEmpty ? LuxuryColors.glassBlack : LuxuryColors.gold.opacity(0.2))
                                    .clipShape(Circle())
                            }
                            .disabled(messageText.isEmpty)
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                    .background(
                        Rectangle()
                            .fill(LuxuryGradients.blackGradient)
                            .ignoresSafeArea(edges: .bottom)
                    )
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            messagingManager.loadMessages(for: booking)
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        messagingManager.sendMessage(messageText, from: .user)
        messageText = ""
        showingQuickReplies = false
        LuxuryHaptics.light()
        
        // Simulate chauffeur response after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 2...5)) {
            messagingManager.simulateChauffeurResponse()
        }
    }
    
    private func callChauffeur() {
        if let url = URL(string: "tel:\(booking.chauffeur.phone)") {
            UIApplication.shared.open(url)
        }
    }
    
    private let quickReplies = [
        "Thank you",
        "I'm ready",
        "Running 5 minutes late",
        "Please wait",
        "Where are you?",
        "I'm here",
        "Change of plans"
    ]
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.sender == .user {
                Spacer()
            }
            
            VStack(alignment: message.sender == .user ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(LuxuryFonts.body)
                    .foregroundColor(message.sender == .user ? LuxuryColors.deepBlack : LuxuryColors.platinum)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(message.sender == .user ? LuxuryColors.gold : LuxuryColors.glassBlack)
                    )
                
                Text(message.timestamp, formatter: messageTimeFormatter)
                    .font(LuxuryFonts.caption)
                    .foregroundColor(LuxuryColors.silver.opacity(0.7))
                    .padding(.horizontal, 8)
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: message.sender == .user ? .trailing : .leading)
            
            if message.sender == .chauffeur {
                Spacer()
            }
        }
    }
}

// MARK: - Messaging Manager
class MessagingManager: ObservableObject {
    @Published var messages: [ChatMessage] = []
    
    private let chauffeurResponses = [
        "Thank you for your message. I'm on my way to pick you up.",
        "I'll be there in approximately 5 minutes.",
        "Traffic is light today, we should arrive on time.",
        "I have your champagne chilled and ready.",
        "Please let me know if you need anything during our journey.",
        "I'm familiar with a scenic route if you're interested.",
        "The vehicle is climate controlled to your preference.",
        "I'll be waiting in the designated pickup area.",
        "Would you like me to suggest any interesting stops along the way?",
        "Your comfort is my priority. Please don't hesitate to ask for anything."
    ]
    
    func loadMessages(for booking: ActiveBooking) {
        // Load initial welcome message
        let welcomeMessage = ChatMessage(
            id: UUID().uuidString,
            content: "Good day! I'm \(booking.chauffeur.name), your professional chauffeur for today's journey to \(booking.destinationAddress). I'll be arriving shortly in our \(booking.vehicle.model). Please feel free to message me with any questions or special requests.",
            sender: .chauffeur,
            timestamp: Date().addingTimeInterval(-600) // 10 minutes ago
        )
        
        messages = [welcomeMessage]
    }
    
    func sendMessage(_ content: String, from sender: MessageSender) {
        let message = ChatMessage(
            id: UUID().uuidString,
            content: content,
            sender: sender,
            timestamp: Date()
        )
        
        withAnimation(.easeInOut(duration: 0.3)) {
            messages.append(message)
        }
    }
    
    func simulateChauffeurResponse() {
        let randomResponse = chauffeurResponses.randomElement() ?? "Thank you for your message."
        sendMessage(randomResponse, from: .chauffeur)
    }
}

// MARK: - Chat Message Model
struct ChatMessage: Identifiable {
    let id: String
    let content: String
    let sender: MessageSender
    let timestamp: Date
}

enum MessageSender {
    case user
    case chauffeur
}

// MARK: - Message Time Formatter
private let messageTimeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter
}()

#Preview {
    MessagingView(booking: ActiveBooking.mockBooking)
}