import { STUDENT_ABOUT_MAX } from '../profile.constants.js';
import { ProfileAssistant, type AssistantMessage, type AssistantTurn } from './profile-assistant.js';

/**
 * Canned answers for development and tests (PROFILE_ASSISTANT="mock"): no model is called.
 * It asks one question, then suggests the listed skills whose first word the student used.
 */
export class MockProfileAssistant extends ProfileAssistant {
  readonly available = true;

  async turn(messages: AssistantMessage[], skillNames: string[]): Promise<AssistantTurn> {
    const said = messages.filter((m) => m.role === 'user').map((m) => m.content);
    if (said.length < 2) {
      return {
        reply:
          '(Development stand-in, not the real assistant.) Thanks. What kind of work have you done before, or would you like to try?',
        proposal: null,
      };
    }
    const text = said.join(' ').toLowerCase();
    const firstWord = (name: string) => name.toLowerCase().split(/[\s:]/)[0];
    const skills = skillNames.filter((name) => text.includes(firstWord(name)));
    return {
      reply: '(Development stand-in.) Here is a suggestion. You can use it or keep chatting.',
      proposal: {
        skills: skills.length > 0 ? skills : skillNames.slice(0, 1),
        about: said.join(' ').slice(0, STUDENT_ABOUT_MAX),
      },
    };
  }
}
