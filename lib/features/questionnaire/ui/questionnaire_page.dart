import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Question {
  final String questionText;
  final String? helpText;
  bool? answer; // true for Yes, false for No, null for not answered

  Question({required this.questionText, this.helpText, this.answer});
}

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  final List<Question> _questions = [
    Question(
      questionText:
          "Avez-vous voyagé hors du Burkina Faso au cours des 3 derniers mois ?",
      helpText:
          "Certaines régions présentent des risques de maladies transmissible par le sang.",
    ),
    Question(
      questionText:
          "Avez-vous eu des symptômes de rhume, grippe ou fièvre au cours des 7 derniers jours ?",
      helpText: "Un état de santé optimal est requis pour le don.",
    ),
    Question(
      questionText:
          "Avez-vous pris des médicaments (antibiotiques, aspirine, etc.) récemment ?",
      helpText: "Certains médicaments peuvent affecter l'éligibilité.",
    ),
    Question(
      questionText:
          "Avez-vous eu des relations sexuelles à risque au cours des 6 derniers mois ?",
      helpText: "Prévention des maladies sexuellement transmissibles.",
    ),
    Question(
      questionText:
          "Avez-vous eu des tatouages, piercings ou acupuncture au cours des 4 derniers mois ?",
      helpText: "Risque de transmission d'infections.",
    ),
    Question(
      questionText: "Avez-vous déjà été transfusé(e) ou greffé(e) ?",
      helpText: "Critères d'éligibilité spécifiques dans ces cas.",
    ),
    Question(
      questionText:
          "Souffrez-vous d'une maladie chronique (diabète, hypertension, etc.) ?",
      helpText: "Évalue la compatibilité avec le don.",
    ),
    Question(
      questionText:
          "Êtes-vous enceinte ou avez-vous accouché il y a moins de 6 mois ?",
      helpText: "Contre-indication temporaire pour le don de sang.",
    ),
  ];

  bool get _isFormValid {
    return _questions
        .every((q) => q.answer != null); // Toutes les questions ont une réponse
  }

  void _submitQuestionnaire() {
    if (_isFormValid) {
      bool canDonate = true;
      String message =
          "Félicitations ! Vous semblez éligible pour le don de sang. ❤️";
      Color snackBarColor = Colors.green;

      // Vérifier si une réponse "Non" indique une inéligibilité
      for (var q in _questions) {
        if (q.answer == false) {
          // Supposons que "Non" à la plupart de ces questions rend inéligible
          canDonate = false;
          message =
              "Votre questionnaire indique que vous pourriez ne pas être éligible au don de sang. "
              "Veuillez consulter un professionnel de la santé pour plus d'informations.";
          snackBarColor = Colors.orange;
          break;
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: snackBarColor,
          duration: const Duration(seconds: 5),
        ),
      );
      Navigator.pop(context, canDonate); // Retourne le résultat
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              "Veuillez répondre à toutes les questions avant de soumettre."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Questionnaire de Santé'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              'Veuillez répondre honnêtement aux questions suivantes pour déterminer votre éligibilité au don de sang.',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.grey.shade700),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${question.questionText}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (question.helpText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              question.helpText!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey.shade600),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            ChoiceChip(
                              label: const Text('Oui'),
                              selected: question.answer == true,
                              onSelected: (selected) {
                                setState(() {
                                  question.answer = selected ? true : null;
                                });
                              },
                              selectedColor: Colors.red.shade100,
                              labelStyle: TextStyle(
                                  color: question.answer == true
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade800),
                              side: BorderSide(
                                  color: question.answer == true
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade400),
                            ),
                            ChoiceChip(
                              label: const Text('Non'),
                              selected: question.answer == false,
                              onSelected: (selected) {
                                setState(() {
                                  question.answer = selected ? false : null;
                                });
                              },
                              selectedColor: Colors.red.shade100,
                              labelStyle: TextStyle(
                                  color: question.answer == false
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade800),
                              side: BorderSide(
                                  color: question.answer == false
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey.shade400),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitQuestionnaire,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('VALIDER LE QUESTIONNAIRE'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
