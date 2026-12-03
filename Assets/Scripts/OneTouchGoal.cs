using System;
using UnityEngine;

[RequireComponent(typeof(BoxCollider))]
public class OneTouchGoal : MonoBehaviour
{
    public static event Action<int> GoalScored;

    [SerializeField] private int teamId;
    private bool recentlyScored;

    public void ConfigureTeam(int id) => teamId = id;

    private void Reset()
    {
        GetComponent<BoxCollider>().isTrigger = true;
    }

    private void OnTriggerEnter(Collider other)
    {
        if (recentlyScored || !other.GetComponentInParent<OneTouchBall>()) return;
        recentlyScored = true;
        GoalScored?.Invoke(teamId);
        Invoke(nameof(ResetGoal), 1.5f);
    }

    private void ResetGoal() => recentlyScored = false;
}
