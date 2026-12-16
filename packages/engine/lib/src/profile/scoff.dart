// The SCOFF questionnaire (Morgan, Reid and Lacey, BMJ 1999;319:1467), used
// as a gate at sign-up (0003 part 4.1): five yes/no questions, positive at
// 2 or more "yes", scored exactly as published and taken as a whole. The
// English wording is the published one; the stone item reads "about
// 6.35 kg (one stone)" as 0003 decides. The answers are never stored and
// the result is never shown: it only switches protections on.
//
// Romanian: 0003 requires a forward translation, a blind back-translation
// and reconciliation, with both translators recorded in knowledge/. That
// has not been done, so there is no Romanian text here yet.

/// The five questions, in the published order.
const scoffQuestions = [
  'Do you make yourself sick because you feel uncomfortably full?',
  'Do you worry you have lost control over how much you eat?',
  'Have you recently lost more than about 6.35 kg (one stone) in a 3 month period?',
  'Do you believe yourself to be fat when others say you are too thin?',
  'Would you say that food dominates your life?',
];

/// 2 or more "yes" of the five answers (Morgan 1999's cut-off, unchanged).
bool scoffPositive(List<bool> answers) {
  if (answers.length != scoffQuestions.length) {
    throw ArgumentError.value(answers, 'answers', 'The SCOFF has exactly ${scoffQuestions.length} answers');
  }
  return answers.where((yes) => yes).length >= 2;
}

/// The ARFID question (0003 part 4.1, added from 0015): no validated single
/// item exists, so this is Nouri's plain wording (grade C). A gate, never a
/// result.
const restrictionQuestion =
    'Do you avoid or limit foods for reasons other than weight or shape? '
    'For example fear of choking or being sick, textures or smells, or little interest in eating.';

/// The eating-disorder history question (0003 part 4.1: always asked).
const eatingDisorderHistoryQuestion = 'Have you ever had an eating disorder, or been treated for one?';
