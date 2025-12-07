from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
from grading_logic import EdexcelGrader

app = FastAPI(title="Edexcel RS Route A Examiner API")

# Mock LLM Client
class MockLLM:
    pass

grader = EdexcelGrader(llm_client=MockLLM())

class Submission(BaseModel):
    student_id: str
    question_id: str
    question_type: str  # 'a', 'b', 'c', 'd'
    question_text: str
    student_answer: str
    max_marks: int

class GradeResponse(BaseModel):
    question_type: str
    marks_awarded: int
    max_marks: int
    sowa_detected: bool
    ao_type: str
    examiner_commentary: str
    improvement_area: str
    topic_tag: str

@app.get("/")
async def root():
    return {"status": "Edexcel Examiner API is running"}

@app.post("/grade", response_model=GradeResponse)
async def grade_submission(submission: Submission):
    if submission.question_type not in ['a', 'b', 'c', 'd']:
        raise HTTPException(status_code=400, detail="Invalid question type. Must be a, b, c, or d.")

    # Call the grading logic
    result = await grader.grade_answer(
        question_type=submission.question_type,
        question_text=submission.question_text,
        student_answer=submission.student_answer,
        max_marks=submission.max_marks
    )

    # Apply rigid programmatic caps
    final_result = grader.apply_edexcel_caps(result, submission.question_type)

    return GradeResponse(
        question_type=final_result['question_type'],
        marks_awarded=final_result['marks_awarded'],
        max_marks=final_result['max_marks'],
        sowa_detected=final_result.get('sowa_detected', False),
        ao_type=final_result['ao_type'],
        examiner_commentary=final_result['examiner_commentary'],
        improvement_area=final_result.get('improvement_area', ""),
        topic_tag=final_result.get('topic_tag', "General")
    )
