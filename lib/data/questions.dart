// All quiz categories and their questions.
// To add a question: copy one Question(...) block and change the text.

import 'package:flutter/material.dart';

import '../models/question.dart';

/// Seconds the user has to answer each question.
const int secondsPerQuestion = 15;

class QuizCategory {
  final String name;
  final IconData icon;

  /// Two colors for the category card's gradient.
  final List<Color> colors;
  final List<Question> questions;

  const QuizCategory({
    required this.name,
    required this.icon,
    required this.colors,
    required this.questions,
  });
}

/// Returns the category's questions in a new random order each game.
List<Question> shuffledQuestions(QuizCategory category) =>
    List.of(category.questions)..shuffle();

const List<QuizCategory> quizCategories = [
  QuizCategory(
    name: 'General',
    icon: Icons.public,
    colors: [Color(0xFF6C4DF6), Color(0xFFA77BF3)],
    questions: [
      Question(
        text: 'What is the capital of Japan?',
        options: ['Kyoto', 'Osaka', 'Tokyo', 'Nagoya'],
        correctIndex: 2,
      ),
      Question(
        text: 'What is the largest ocean on Earth?',
        options: ['Atlantic', 'Pacific', 'Indian', 'Arctic'],
        correctIndex: 1,
      ),
      Question(
        text: 'How many continents are there?',
        options: ['5', '6', '7', '8'],
        correctIndex: 2,
      ),
      Question(
        text: 'What is the longest river in Africa?',
        options: ['Congo', 'Niger', 'Zambezi', 'Nile'],
        correctIndex: 3,
      ),
      Question(
        text: 'What is the currency of the United Kingdom?',
        options: ['Euro', 'Pound sterling', 'Dollar', 'Franc'],
        correctIndex: 1,
      ),
      Question(
        text: 'How many days are in a leap year?',
        options: ['364', '365', '366', '367'],
        correctIndex: 2,
      ),
      Question(
        text: 'In which country are the Pyramids of Giza?',
        options: ['Egypt', 'Mexico', 'Sudan', 'Peru'],
        correctIndex: 0,
      ),
      Question(
        text: 'What is the largest country by area?',
        options: ['Canada', 'China', 'USA', 'Russia'],
        correctIndex: 3,
      ),
      Question(
        text: 'What is the smallest country in the world?',
        options: ['Monaco', 'Vatican City', 'Malta', 'San Marino'],
        correctIndex: 1,
      ),
      Question(
        text: 'Which language has the most native speakers?',
        options: ['English', 'Spanish', 'Mandarin Chinese', 'Arabic'],
        correctIndex: 2,
      ),
    ],
  ),
  QuizCategory(
    name: 'Science',
    icon: Icons.science,
    colors: [Color(0xFF1A73E8), Color(0xFF00A3D9)],
    questions: [
      Question(
        text: 'Which planet is known as the Red Planet?',
        options: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
        correctIndex: 1,
      ),
      Question(
        text: 'What is the chemical formula of water?',
        options: ['CO2', 'O2', 'H2O', 'NaCl'],
        correctIndex: 2,
      ),
      Question(
        text: 'Which gas do plants absorb from the air?',
        options: ['Oxygen', 'Nitrogen', 'Hydrogen', 'Carbon dioxide'],
        correctIndex: 3,
      ),
      Question(
        text: 'What is at the center of an atom?',
        options: ['Electron', 'Nucleus', 'Molecule', 'Cell'],
        correctIndex: 1,
      ),
      Question(
        text: 'At what temperature does water boil at sea level?',
        options: ['90 °C', '100 °C', '110 °C', '120 °C'],
        correctIndex: 1,
      ),
      Question(
        text: 'What is the largest planet in our solar system?',
        options: ['Earth', 'Saturn', 'Jupiter', 'Neptune'],
        correctIndex: 2,
      ),
      Question(
        text: 'What is the hardest natural substance?',
        options: ['Gold', 'Iron', 'Diamond', 'Quartz'],
        correctIndex: 2,
      ),
      Question(
        text: 'How many bones are in the adult human body?',
        options: ['186', '206', '226', '256'],
        correctIndex: 1,
      ),
      Question(
        text: 'Which organ pumps blood around the body?',
        options: ['Lungs', 'Liver', 'Brain', 'Heart'],
        correctIndex: 3,
      ),
      Question(
        text: 'About how fast does light travel?',
        options: [
          '300 km/s',
          '3,000 km/s',
          '300,000 km/s',
          '3,000,000 km/s',
        ],
        correctIndex: 2,
      ),
    ],
  ),
  QuizCategory(
    name: 'Technology',
    icon: Icons.computer,
    colors: [Color(0xFF0B9E5C), Color(0xFF2FB98D)],
    questions: [
      Question(
        text: 'Which company created Flutter?',
        options: ['Apple', 'Microsoft', 'Google', 'Meta'],
        correctIndex: 2,
      ),
      Question(
        text: 'Which programming language does Flutter use?',
        options: ['Java', 'Dart', 'Kotlin', 'Swift'],
        correctIndex: 1,
      ),
      Question(
        text: 'What does CPU stand for?',
        options: [
          'Central Processing Unit',
          'Computer Personal Unit',
          'Central Program Utility',
          'Control Processing Unit',
        ],
        correctIndex: 0,
      ),
      Question(
        text: 'What does HTML stand for?',
        options: [
          'High Text Machine Language',
          'HyperText Markup Language',
          'Home Tool Markup Language',
          'Hyperlink Text Mode Language',
        ],
        correctIndex: 1,
      ),
      Question(
        text: 'Which digits does the binary system use?',
        options: ['0 and 1', '1 and 2', '0 to 9', '0 to 7'],
        correctIndex: 0,
      ),
      Question(
        text: 'Which company makes the iPhone?',
        options: ['Samsung', 'Apple', 'Huawei', 'Nokia'],
        correctIndex: 1,
      ),
      Question(
        text: 'What does RAM stand for?',
        options: [
          'Read Access Memory',
          'Random Access Memory',
          'Rapid Action Memory',
          'Run All Memory',
        ],
        correctIndex: 1,
      ),
      Question(
        text: 'How many bits are in one byte?',
        options: ['4', '8', '16', '32'],
        correctIndex: 1,
      ),
      Question(
        text: 'Which of these is a mobile operating system?',
        options: ['Photoshop', 'Excel', 'Android', 'Chrome'],
        correctIndex: 2,
      ),
      Question(
        text: 'In Flutter, which method updates the screen in a StatefulWidget?',
        options: ['build()', 'setState()', 'runApp()', 'dispose()'],
        correctIndex: 1,
      ),
    ],
  ),
  QuizCategory(
    name: 'Sports',
    icon: Icons.sports_soccer,
    colors: [Color(0xFFFF7A00), Color(0xFFE52E71)],
    questions: [
      Question(
        text: 'How many players does each football team have on the field?',
        options: ['9', '10', '11', '12'],
        correctIndex: 2,
      ),
      Question(
        text: 'Which country won the 2022 FIFA World Cup?',
        options: ['France', 'Brazil', 'Argentina', 'Croatia'],
        correctIndex: 2,
      ),
      Question(
        text: 'How often are the Summer Olympic Games held?',
        options: ['Every year', 'Every 2 years', 'Every 4 years', 'Every 5 years'],
        correctIndex: 2,
      ),
      Question(
        text: 'Which sport uses a shuttlecock?',
        options: ['Tennis', 'Badminton', 'Squash', 'Volleyball'],
        correctIndex: 1,
      ),
      Question(
        text: 'How many rings are on the Olympic flag?',
        options: ['4', '5', '6', '7'],
        correctIndex: 1,
      ),
      Question(
        text: "What is the nickname of Egypt's national football team?",
        options: ['The Eagles', 'The Lions', 'The Pharaohs', 'The Falcons'],
        correctIndex: 2,
      ),
      Question(
        text: 'In basketball, how many points is a shot from behind the arc?',
        options: ['1', '2', '3', '4'],
        correctIndex: 2,
      ),
      Question(
        text: 'Which Grand Slam tennis tournament is played on clay?',
        options: ['Wimbledon', 'US Open', 'Australian Open', 'French Open'],
        correctIndex: 3,
      ),
      Question(
        text: 'How long is a marathon?',
        options: ['21.1 km', '30 km', '42.195 km', '50 km'],
        correctIndex: 2,
      ),
      Question(
        text: 'In which country is Wimbledon played?',
        options: ['USA', 'France', 'Australia', 'England'],
        correctIndex: 3,
      ),
    ],
  ),
];
