const express = require("express");
const admin = require("firebase-admin");
const bodyParser = require("body-parser");
const serviceAccount = require("./service.json");
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const app = express();
app.use(bodyParser.json());
app.post("/send-to-all", async (req, res) => {
  try {
    const { title, body } = req.body;
    const message = {
      notification: {
        title: title || "Default Title",
        body: body || "Default message body",
      },
      data: {},
      android: {
        priority: "high",
        notification: {
          sound: "default",
          channel_id: "default_channel",
        },
      },
      topic: "chat",
    };

    const response = await admin.messaging().send(message);

    res.json({
      success: true,
      message: "Notification sent to all users",
      response,
    });
  } catch (error) {
    console.error("Error sending to all:", error);
    res.status(500).json({ error: error.message });
  }
});
app.listen(3000, () => {
  console.log(`Server running on port 3000`);
});
