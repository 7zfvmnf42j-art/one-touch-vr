using UnityEngine;

public class OneTouchScoreboard : MonoBehaviour
{
    [SerializeField] private int blueScore;
    [SerializeField] private int orangeScore;

    private void OnEnable() => OneTouchGoal.GoalScored += AddGoal;
    private void OnDisable() => OneTouchGoal.GoalScored -= AddGoal;

    private void AddGoal(int teamId)
    {
        if (teamId == 0) blueScore++;
        else orangeScore++;
        Debug.Log($"ONE TOUCH | BLUE {blueScore} - {orangeScore} ORANGE");
    }

    public void ResetScore()
    {
        blueScore = 0;
        orangeScore = 0;
        Debug.Log("ONE TOUCH | Score reset");
    }
}
