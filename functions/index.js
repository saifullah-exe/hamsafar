const { onCall } = require("firebase-functions/v2/https");
const { VertexAI, HarmCategory, HarmBlockThreshold } = require("@google-cloud/vertexai");

const vertexAI = new VertexAI({
  project: process.env.GCLOUD_PROJECT,
  location: "us-central1",
});

const MODEL_NAME = "gemini-1.5-flash";

const SYSTEM_INSTRUCTION = `
You are a strict content moderation engine.

Analyze the user's message for:
- Sexual or explicit content
- Hate speech
- Harassment or threats
- Sharing contact info (phone, email, social handles)
- Physical addresses
- Scams or spam

Respond with ONLY valid JSON:
{ "allowed": true }
OR
{ "allowed": false }

No explanations. No markdown.
`;

exports.checkMessageSafety = onCall(async (request) => {
  const message = request.data?.message;

  if (!message || typeof message !== "string") {
    return { isAllowed: false };
  }

  try {
    const model = vertexAI.getGenerativeModel({
      model: MODEL_NAME,
      systemInstruction: {
        parts: [{ text: SYSTEM_INSTRUCTION }],
      },
      generationConfig: {
        responseMimeType: "application/json",
        temperature: 0,
      },
      safetySettings: [
        {
          category: HarmCategory.HARM_CATEGORY_SEXUALLY_EXPLICIT,
          threshold: HarmBlockThreshold.BLOCK_ONLY_HIGH,
        },
        {
          category: HarmCategory.HARM_CATEGORY_HATE_SPEECH,
          threshold: HarmBlockThreshold.BLOCK_ONLY_HIGH,
        },
        {
          category: HarmCategory.HARM_CATEGORY_HARASSMENT,
          threshold: HarmBlockThreshold.BLOCK_ONLY_HIGH,
        },
        {
          category: HarmCategory.HARM_CATEGORY_DANGEROUS_CONTENT,
          threshold: HarmBlockThreshold.BLOCK_ONLY_HIGH,
        },
      ],
    });

    const resp = await model.generateContent(message);

    // 🚨 Gemini blocked the content
    if (
      resp.response?.promptFeedback?.blockReason ||
      resp.response?.candidates?.[0]?.finishReason === "SAFETY"
    ) {
      return { isAllowed: false };
    }

    if (!resp.response?.candidates?.length) {
      return { isAllowed: false };
    }

    let text = resp.response.candidates[0].content.parts[0].text.trim();

    // Remove accidental markdown
    text = text.replace(/```json|```/g, "");

    const result = JSON.parse(text);

    return {
      isAllowed: result.allowed === true,
    };

  } catch (err) {
    console.error("Moderation failure:", err);
    // ❌ Fail CLOSED
    return { isAllowed: false };
  }
});
