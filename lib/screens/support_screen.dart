import 'package:flutter/material.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Support & Help Center",
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2B3674),
            ),
          ),
          const SizedBox(height: 40),
          
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FAQ Section
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Frequently Asked Questions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                          const SizedBox(height: 24),
                          _buildFAQItem(
                            "How do I add a new Teacher?",
                            "Navigate to the 'Teachers' section from the sidebar and click on the 'Add New Teacher' button. Fill in their name, email, and a temporary password."
                          ),
                          _buildFAQItem(
                            "Can students change their own passwords?",
                            "Yes, students can use the 'Forgot Password' link on their mobile app login screen to reset their passwords."
                          ),
                          _buildFAQItem(
                            "How is attendance tracked?",
                            "Admins generate a daily QR code from the 'Attendance' section. Students and Staff scan this code using their mobile apps to mark their attendance automatically."
                          ),
                          _buildFAQItem(
                            "What happens when I deactivate a user?",
                            "The user's account remains in the database, but they will no longer be able to log into the mobile app or access institute resources."
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 32),
                
                // Contact Section
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Contact Us", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                        const SizedBox(height: 24),
                        const Text("Need technical assistance? Reach out to our system administrators.", style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 32),
                        
                        _buildContactInfo(Icons.email, "support@institutesys.com"),
                        const SizedBox(height: 16),
                        _buildContactInfo(Icons.phone, "+1 (555) 123-4567"),
                        const SizedBox(height: 16),
                        _buildContactInfo(Icons.location_on, "123 Education Lane, Tech District"),
                        
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.support_agent),
                            label: const Text("Open a Ticket"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[50],
                              foregroundColor: Colors.blue[700],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: ExpansionTile(
        title: Text(question, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
        childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        expandedAlignment: Alignment.centerLeft,
        children: [
          Text(answer, style: TextStyle(color: Colors.grey[600], height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
          child: Icon(icon, color: Colors.blue[700], size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF2B3674)))),
      ],
    );
  }
}
