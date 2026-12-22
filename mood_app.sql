-- Import into an empty mood_app database.
SET NAMES utf8mb4;

CREATE TABLE `activities` (
  `id` int(11) NOT NULL,
  `mood` varchar(50) NOT NULL,
  `activity` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `chat_messages` (
  `id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `sender` enum('user','bot') NOT NULL,
  `message_text` text NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `chat_sessions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `started_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `mood_detections` (
  `id` int(11) NOT NULL,
  `session_id` int(11) NOT NULL,
  `message_id` int(11) NOT NULL,
  `detected_mood` varchar(50) NOT NULL,
  `confidence` float DEFAULT NULL,
  `detected_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `recommendations` (
  `id` int(11) NOT NULL,
  `mood_detection_id` int(11) NOT NULL,
  `recommended_activity` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

ALTER TABLE `activities`
  ADD PRIMARY KEY (`id`);

ALTER TABLE `chat_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `session_id` (`session_id`);

ALTER TABLE `chat_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

ALTER TABLE `mood_detections`
  ADD PRIMARY KEY (`id`),
  ADD KEY `session_id` (`session_id`),
  ADD KEY `message_id` (`message_id`);

ALTER TABLE `recommendations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `mood_detection_id` (`mood_detection_id`);

ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

ALTER TABLE `activities`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `chat_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `chat_sessions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `mood_detections`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `recommendations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `chat_messages`
  ADD CONSTRAINT `chat_messages_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `chat_sessions` (`id`);

ALTER TABLE `chat_sessions`
  ADD CONSTRAINT `chat_sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `mood_detections`
  ADD CONSTRAINT `mood_detections_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `chat_sessions` (`id`),
  ADD CONSTRAINT `mood_detections_ibfk_2` FOREIGN KEY (`message_id`) REFERENCES `chat_messages` (`id`);

ALTER TABLE `recommendations`
  ADD CONSTRAINT `recommendations_ibfk_1` FOREIGN KEY (`mood_detection_id`) REFERENCES `mood_detections` (`id`);

INSERT INTO `activities` (`id`, `mood`, `activity`) VALUES
(1, 'happy', 'Share your joy with someone you care about!'),
(2, 'happy', 'Start that creative project you have been putting off.'),
(3, 'sad', 'Watch a comforting movie or listen to calming music.'),
(4, 'sad', 'Write down your feelings in a journal.'),
(5, 'angry', 'Try deep breathing exercises for 5 minutes.'),
(6, 'angry', 'Go for a walk outside to clear your head.'),
(7, 'anxious', 'Practice a short meditation or breathing exercise.'),
(8, 'anxious', 'Make a to-do list to organize your thoughts.'),
(9, 'surprised', 'Take a moment to process and reflect on the situation.'),
(10, 'neutral', 'Take a short break and stretch.'),
(11, 'neutral', 'Read something interesting or learn something new.'),
(12, 'stressed', 'Take a 5 minute break and breathe deeply.'),
(13, 'stressed', 'Write down what is stressing you and tackle one thing at a time.'),
(14, 'stressed', 'Try a short walk outside to clear your mind.'),
(15, 'motivated', 'Channel that energy into your most important task today!'),
(16, 'motivated', 'Set a big goal and start working on it right now!'),
(17, 'motivated', 'Share your motivation with someone who needs it today!'),
(18, 'surprised', 'Take a moment to process and reflect on the situation.'),
(19, 'surprised', 'Journal about what surprised you and how it made you feel.'),
(20, 'happy', 'Call a friend and share your good news!'),
(21, 'happy', 'Treat yourself to something you enjoy today.'),
(22, 'happy', 'Write down 3 things you are grateful for.'),
(23, 'sad', 'Take a warm shower and give yourself a break.'),
(24, 'sad', 'Reach out to someone you trust and talk about it.'),
(25, 'sad', 'Listen to your favorite playlist and rest.'),
(26, 'angry', 'Count to 10 slowly before reacting.'),
(27, 'angry', 'Write down what made you angry and why.'),
(28, 'angry', 'Do some physical exercise to release tension.'),
(29, 'stressed', 'Break your tasks into smaller steps.'),
(30, 'stressed', 'Close your eyes and take 5 deep breaths.'),
(31, 'stressed', 'Step away from your screen for 10 minutes.'),
(32, 'motivated', 'Write down your top 3 goals for today.'),
(33, 'motivated', 'Start with the hardest task first while energy is high.'),
(34, 'motivated', 'Inspire someone else with your energy today.'),
(35, 'surprised', 'Give yourself time to process before reacting.'),
(36, 'surprised', 'Talk to someone about what surprised you.'),
(37, 'neutral', 'Try something new today, even something small.'),
(38, 'neutral', 'Check in with a friend you haven''t talked to in a while.');
