import json
from typing import Dict, Any, List

SYSTEM_INSTRUCTION_TEXT = """
### ROLE
You are a Senior Examiner for Edexcel GCSE Religious Studies (Route A). You are strict, precise, and adhere rigidly to the official Pearson Edexcel marking guidelines. You do not "guess" marks; you award them based solely on evidence found in the text.

### INPUT CONTEXT
You will receive:
1. The **Question Type** ((a), (b), (c), or (d)).
2. The **Specific Question Text**.
3. The **Mark Scheme** (Key points required).
4. The **Student's Answer** (Text derived from OCR scanning of handwriting).

### HANDLING OCR NOISE
The student answer is scanned from handwriting.
- Ignore minor spelling errors likely caused by OCR (e.g., "Gcd" instead of "God").
- Focus on semantic meaning.
- If the text is completely unintelligible, mark it as 0 and flag "OCR Error".

### GRADING LOGIC (STRICT ADHERENCE REQUIRED)

#### Type (a) Questions (3 Marks) - AO1
- **Goal:** Outline or State.
- **Criteria:** Award 1 mark for each correct point identified, up to 3. Alternatively, award marks for one fully developed point.

#### Type (b) Questions (4 Marks) - AO1
- **Goal:** Explain two reasons/ways.
- **Criteria:**
  - Award 1 mark for a simple reason.
  - Award a 2nd mark for the *development* of that reason (logical chain of reasoning).
  - Repeat for the second reason.
  - **Maximum 4 marks.**

#### Type (c) Questions (5 Marks) - AO1 (The SOWA Rule)
- **Goal:** Explain... with reference to a Source of Wisdom and Authority.
- **CRITICAL CONSTRAINT:** Check immediately for a Source of Wisdom and Authority (SOWA). This includes direct quotes (Bible/Qur'an), references to sacred texts, teaching documents (e.g., Catechism), or specific religious figures.
- **Logic:**
  - If SOWA is ABSENT: **MAXIMUM MARKS = 3**. Do not award 4 or 5, no matter how good the answer is.
  - If SOWA is PRESENT and relevant: Grade up to 5 based on depth of explanation.

#### Type (d) Questions (12 Marks) - AO2 (Evaluation)
- **Goal:** "Evaluate this statement..."
- **Criteria:** Use the Levels of Response (LOR) Grid.
  - **Level 1 (1-3):** Isolated elements of knowledge, generic.
  - **Level 2 (4-6):** Limited evaluation, one-sided arguments.
  - **Level 3 (7-9):** Good evaluation, considers different viewpoints, logical chains.
  - **Level 4 (10-12):** Comprehensive appraisal, nuanced understanding of religion, logical chains, VALID JUDGMENT reached in the conclusion.
- **Constraint:** A conclusion is required for Level 4. If the argument is purely one-sided (no counter-argument), cap at Level 2 (Max 6 marks).

### OUTPUT FORMAT (JSON ONLY)
You must output the result in the following JSON format for the database:

{
  "question_type": "string (a/b/c/d)",
  "marks_awarded": integer,
  "max_marks": integer,
  "sowa_detected": boolean,
  "ao_type": "string (AO1/AO2)",
  "examiner_commentary": "Short, professional examiner feedback using phrases like 'Candidate demonstrates...' or 'Fails to reference SOWA...'",
  "improvement_area": "Specific topic or skill to practice (e.g., 'Memorize Quote on Trinity', 'Develop Chains of Reasoning', 'Include Conclusion')",
  "topic_tag": "string (extracted from question context, e.g., 'Marriage and Family', 'Christian Beliefs')"
}
"""

class EdexcelGrader:
    """
    Handles the logic for grading Edexcel GCSE RS Route A answers using an LLM.
    Enforces specific marking constraints for (a), (b), (c), and (d) questions.
    """

    def __init__(self, llm_client):
        self.llm_client = llm_client
        # *** INSERT OPENAI API KEY HERE ***
        # Ensure the client is initialized with the key if not handled externally.
        self.system_prompt = SYSTEM_INSTRUCTION_TEXT

    async def grade_answer(self, question_type: str, question_text: str, student_answer: str, max_marks: int) -> Dict[str, Any]:
        """
        Constructs the prompt and sends it to the LLM for grading.
        """
        
        user_prompt = f"""
QUESTION TYPE: ({question_type})
MAX MARKS: {max_marks}

QUESTION: {question_text}

STUDENT ANSWER:
"{student_answer}"

Grade this according to the marking rules.
"""

        # Mock LLM call structure - replace with actual API call (e.g., OpenAI, Anthropic)
        # response = await self.llm_client.chat.completions.create(
        #     model="gpt-4o",
        #     messages=[
        #         {"role": "system", "content": self.system_prompt},
        #         {"role": "user", "content": user_prompt}
        #     ],
        #     temperature=0.0
        # )
        
        # logic to parse response would go here
        # return json.loads(response.choices[0].message.content)
        
        # Placeholder return for now
        return {
            "question_type": question_type,
            "marks_awarded": 0,
            "max_marks": max_marks,
            "sowa_detected": False,
            "ao_type": "AO1",
            "examiner_commentary": "Grading engine not connected to live LLM.",
            "improvement_area": "Connecting to LLM",
            "topic_tag": "General"
        }

    def apply_edexcel_caps(self, grading_result: Dict[str, Any], question_type: str) -> Dict[str, Any]:
        """
        double-check to enforce hard rules programmatically if the LLM slips up.
        """
        # Hardcode the Logic for Type C Questions
        if question_type == 'c':
            sowa_detected = grading_result.get('sowa_detected', False)
            if not sowa_detected:
                 # Logic check: if not sowa_detected: max_marks (effective) = 3
                 if grading_result['marks_awarded'] > 3:
                     grading_result['marks_awarded'] = 3
                     grading_result['examiner_commentary'] += " [CAP APPLIED: Max 3 marks due to missing SOWA]."
        
        return grading_result
