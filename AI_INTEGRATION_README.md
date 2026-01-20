# AI Integration Setup Guide

## Overview
The Bangla AI Calculator now includes AI integration using OpenAI's ChatGPT API. This feature allows users to ask math questions and get intelligent responses in both Bangla and English.

## Features
- **Smart Math Solver**: Ask complex math questions and get step-by-step solutions
- **Bilingual Support**: Works in both Bangla and English
- **Calculator Help**: Get assistance with calculator usage
- **General AI Assistant**: Ask general questions beyond math

## Setup Instructions

### 1. Get OpenAI API Key
1. Visit [OpenAI's website](https://platform.openai.com/)
2. Sign up or log in to your account
3. Navigate to API Keys section
4. Create a new API key
5. Copy the API key (starts with `sk-`)

### 2. Configure API Key in App
1. Open the Bangla AI Calculator app
2. Navigate to the AI tab (third tab in bottom navigation)
3. Tap the settings icon (⚙️) in the top-right corner
4. Enter your OpenAI API key in the dialog
5. Tap "Save" (সংরক্ষণ)

### 3. Start Using AI Features
- Ask math questions: "What is 25 × 34?" or "২৫ × ৩৪ কত?"
- Get help: "How do I calculate percentage?" or "শতকরা কিভাবে হিসাব করব?"
- Solve complex problems: "Solve quadratic equation x² + 5x + 6 = 0"

## Usage Examples

### Math Questions (English)
- "What is the square root of 144?"
- "Calculate 15% of 200"
- "Solve: 2x + 5 = 15"
- "What is the area of a circle with radius 7?"

### Math Questions (Bangla)
- "১৪৪ এর বর্গমূল কত?"
- "২০০ এর ১৫% কত?"
- "সমাধান করুন: ২x + ৫ = ১৫"
- "৭ ব্যাসার্ধের বৃত্তের ক্ষেত্রফল কত?"

### General Help
- "How do I use the calculator?"
- "ক্যালকুলেটর কিভাবে ব্যবহার করব?"
- "Explain trigonometry"
- "ত্রিকোণমিতি ব্যাখ্যা করুন"

## Fallback Mode
If no API key is configured, the app will work in fallback mode with basic predefined responses. You'll see a warning message: "⚠️ Note: Configure API key to use full AI features."

## Privacy & Security
- API keys are stored locally on your device using secure storage
- Your conversations are sent to OpenAI's servers for processing
- No conversation history is permanently stored by the app
- You can remove your API key anytime from the settings

## Troubleshooting

### Common Issues
1. **"API key not configured" error**
   - Solution: Add your OpenAI API key through the settings

2. **"AI service currently unavailable" error**
   - Check your internet connection
   - Verify your API key is correct
   - Ensure you have sufficient OpenAI credits

3. **Slow responses**
   - This is normal; AI processing can take a few seconds
   - Check your internet connection speed

### API Key Issues
- Make sure your API key starts with `sk-`
- Verify the key is active in your OpenAI account
- Check if you have sufficient credits in your OpenAI account

## Cost Information
Using the AI features will consume OpenAI API credits. The cost depends on:
- Length of your questions
- Complexity of responses
- Number of interactions

Typical costs are very low (fractions of a cent per question), but monitor your usage in the OpenAI dashboard.

## Technical Details
- Uses OpenAI's GPT-3.5-turbo model
- Maximum response length: 500 tokens
- Request timeout: 30 seconds
- Supports both Bangla and English system prompts

## Support
If you encounter any issues:
1. Check this guide first
2. Verify your API key setup
3. Test with simple questions
4. Check OpenAI service status

Enjoy using the AI-powered features of your Bangla Calculator! 🚀