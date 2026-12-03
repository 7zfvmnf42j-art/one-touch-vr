using UnityEngine;

public class OneTouchScoreboard : MonoBehaviour
{
    [SerializeField] private int blueScore;
    [SerializeField] private int orangeScore;
    [SerializeField] private TextMesh scoreText;

    private void OnEnable() => OneTouchGoal.GoalScored += AddGoal;
    private void OnDisable() => OneTouchGoal.GoalScored -= AddGoal;

    private void Start() => RefreshDisplay();

    private void AddGoal(int teamId)
    {
        if (teamId == 0) blueScore++;
        else orangeScore++;
        RefreshDisplay();
        Debug.Log($"ONE TOUCH | BLUE {blueScore} - {orangeScore} ORANGE");
    }

    public void SetDisplay(TextMesh display)
    {
        scoreText = display;
        RefreshDisplay();
    }

    public void ResetScore()
    {
        blueScore = 0;
        orangeScore = 0;
        RefreshDisplay();
        Debug.Log("ONE TOUCH | Score reset");
    }

    private void RefreshDisplay()
    {
        if (scoreText != null)
            scoreText.text = $"BLUE  {blueScore}   -   {orangeScore}  ORANGE";
    }
}
