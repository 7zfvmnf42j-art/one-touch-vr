using UnityEngine;
using UnityEngine.XR;

/// <summary>
/// Small training-mode helper. Press B/Y on either Quest controller to reset
/// the ball and score after a shot.
/// </summary>
public class OneTouchTrainingMode : MonoBehaviour
{
    [SerializeField] private OneTouchBall ball;
    [SerializeField] private OneTouchScoreboard scoreboard;

    private InputDevice leftController;
    private InputDevice rightController;
    private bool leftWasPressed;
    private bool rightWasPressed;
    private Vector3 ballStartPosition;
    private Quaternion ballStartRotation;

    public void Configure(OneTouchBall trainingBall, OneTouchScoreboard trainingScoreboard)
    {
        ball = trainingBall;
        scoreboard = trainingScoreboard;
        if (ball != null)
        {
            ballStartPosition = ball.transform.position;
            ballStartRotation = ball.transform.rotation;
        }
    }

    private void Update()
    {
        if (!leftController.isValid)
            leftController = InputDevices.GetDeviceAtXRNode(XRNode.LeftHand);
        if (!rightController.isValid)
            rightController = InputDevices.GetDeviceAtXRNode(XRNode.RightHand);

        bool leftPressed = ReadSecondaryButton(leftController);
        bool rightPressed = ReadSecondaryButton(rightController);

        if ((leftPressed && !leftWasPressed) || (rightPressed && !rightWasPressed))
            ResetTraining();

        leftWasPressed = leftPressed;
        rightWasPressed = rightPressed;
    }

    private static bool ReadSecondaryButton(InputDevice device)
    {
        return device.isValid &&
               device.TryGetFeatureValue(CommonUsages.secondaryButton, out bool pressed) &&
               pressed;
    }

    public void ResetTraining()
    {
        if (ball != null)
        {
            Rigidbody body = ball.GetComponent<Rigidbody>();
            if (body != null)
            {
                body.linearVelocity = Vector3.zero;
                body.angularVelocity = Vector3.zero;
                body.position = ballStartPosition;
                body.rotation = ballStartRotation;
            }
            else
            {
                ball.transform.SetPositionAndRotation(ballStartPosition, ballStartRotation);
            }
        }

        if (scoreboard != null)
            scoreboard.ResetScore();

        Debug.Log("ONE TOUCH | Training reset");
    }
}
