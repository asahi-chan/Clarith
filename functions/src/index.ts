import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import { GoogleGenerativeAI } from "@google/generative-ai";
import * as admin from "firebase-admin";

// Firebase Admin SDKの初期化（Firestore操作用）
admin.initializeApp();

export const generateSummary = onCall(
  { secrets: ["GEMINI_API_KEY"] }, // Secret Managerのキーを使用
  async (request) => {
    // 1. 認証チェック（ログインしていないユーザーは拒否）
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "ログインが必要です。");
    }

    const uid = request.auth.uid;
    const apiKey = process.env.GEMINI_API_KEY;

    if (!apiKey) {
      throw new HttpsError("internal", "APIキーが設定されていません。");
    }

    try {
      // 2. Firestoreからユーザーのジャーナルを取得
      const snapshot = await admin
        .firestore()
        .collection("users")
        .doc(uid)
        .collection("journals")
        .orderBy("createdAt", "asc")
        .get();

      if (snapshot.empty) {
        return { summary: "ジャーナルが見つかりませんでした。" };
      }

      // 3. 取得したデータをテキストに連結
      const connectedText = snapshot.docs
        .map((doc) => {
          const data = doc.data();
          return `授業名: ${data.className}, 理由: ${data.reason}, 学んだこと: ${data.learn}, 苦労したこと: ${data.difficulty}, 気分: ${data.mood}`;
        })
        .join("\n\n");

      // 4. Geminiの準備
      const genAI = new GoogleGenerativeAI(apiKey);
      const model = genAI.getGenerativeModel({ model: "gemini-flash-latest" });

      const prompt = `
        以下の学習記録を、ユーザーの成長が分かるように一人称視点でポジティブに300字程度の文章で要約してください！
        学生自身の言葉を重視し、考え方の変化や全体の流れが伝わるように言語化してください！
        (記録内に口語的な表現があれば、適切な言葉に変換して要約してください)

        ---
        ${connectedText}
        ---
      `;

      // 5. 要約生成
      const result = await model.generateContent(prompt);
      const responseText = result.response.text();

      logger.info(`Summary generated for user: ${uid}`);

      return { summary: responseText };

    } catch (error) {
      logger.error("Error generating summary:", error);
      throw new HttpsError("internal", "要約の生成に失敗しました。");
    }
  }
);