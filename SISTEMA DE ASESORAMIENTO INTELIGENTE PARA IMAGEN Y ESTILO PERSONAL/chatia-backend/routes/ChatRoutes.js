const express = require("express");
const router = express.Router();
const { saveMessage, getMessages } = require("../controllers/ChatController");

router.post("/messages", saveMessage);
router.get("/messages/:user_id", getMessages);

module.exports = router;
