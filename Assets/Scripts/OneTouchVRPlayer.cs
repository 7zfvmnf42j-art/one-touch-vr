using UnityEngine;
using UnityEngine.XR;

/// <summary>
/// Lightweight Quest/OpenXR rig. Controller motion is also used as virtual feet:
/// hold the controller trigger while moving it into the ball to kick.
/// </summary>
[RequireComponent(typeof(CharacterController))]
public class OneTouchVRPlayer : MonoBehaviour
{
    [Header("Rig")]
    [SerializeField] private Camera headCamera;
    [SerializeField] private Transform leftHand;
    [SerializeField] private Transform rightHand;
    [Header("Movement")]
    [SerializeField] private float moveSpeed = 2.8f;
    [SerializeField] private float turnSpeed = 100f;
    [SerializeField] private float gravity = -9.81f;
    [Header("Kick")]
    [SerializeField] private float kickReach = 0.42f;
    [SerializeField] private float minimumKickSpeed = 0.65f;
    [SerializeField] private float kickPower = 0.8f;

    private CharacterController character;
    private InputDevice headDevice;
    private InputDevice leftDevice;
    private InputDevice rightDevice;
    private Vector3 verticalVelocity;
    private Vector3 previousLeft;
    private Vector3 previousRight;
    private bool leftWasPressed;
    private bool rightWasPressed;
    private OneTouchBall[] balls;

    private void Awake()
    {
        character = GetComponent<CharacterController>();
        if (headCamera == null) headCamera = GetComponentInChildren<Camera>();
        balls = FindObjectsByType<OneTouchBall>(FindObjectsSortMode.None);
    }

    private void Update()
    {
        RefreshDevices();
        UpdateHeadPose();
        UpdateTrackedPose(leftDevice, leftHand, ref previousLeft, ref leftWasPressed);
        UpdateTrackedPose(rightDevice, rightHand, ref previousRight, ref rightWasPressed);

        Vector2 moveAxis = Vector2.zero;
        if (leftDevice.isValid) leftDevice.TryGetFeatureValue(CommonUsages.primary2DAxis, out moveAxis);
        Vector2 turnAxis = Vector2.zero;
        if (rightDevice.isValid) rightDevice.TryGetFeatureValue(CommonUsages.primary2DAxis, out turnAxis);

        Vector3 forward = headCamera != null ? headCamera.transform.forward : transform.forward;
        forward.y = 0;
        forward.Normalize();
        Vector3 right = headCamera != null ? headCamera.transform.right : transform.right;
        right.y = 0;
        right.Normalize();

        Vector3 horizontal = (forward * moveAxis.y + right * moveAxis.x) * moveSpeed;
        if (character.isGrounded && verticalVelocity.y < 0) verticalVelocity.y = -1f;
        verticalVelocity.y += gravity * Time.deltaTime;
        character.Move((horizontal + verticalVelocity) * Time.deltaTime);
        transform.Rotate(Vector3.up, turnAxis.x * turnSpeed * Time.deltaTime);
    }

    private void RefreshDevices()
    {
        if (!headDevice.isValid)
            headDevice = InputDevices.GetDeviceAtXRNode(XRNode.Head);
        if (!leftDevice.isValid)
            leftDevice = InputDevices.GetDeviceAtXRNode(XRNode.LeftHand);
        if (!rightDevice.isValid)
            rightDevice = InputDevices.GetDeviceAtXRNode(XRNode.RightHand);
    }

    private void UpdateHeadPose()
    {
        if (headCamera == null || !headDevice.isValid) return;
        if (headDevice.TryGetFeatureValue(CommonUsages.devicePosition, out Vector3 headPosition))
            headCamera.transform.localPosition = headPosition;
        if (headDevice.TryGetFeatureValue(CommonUsages.deviceRotation, out Quaternion headRotation))
            headCamera.transform.localRotation = headRotation;
    }

    private void UpdateTrackedPose(InputDevice device, Transform hand, ref Vector3 previousPosition, ref bool wasPressed)
    {
        if (hand == null || !device.isValid) return;
        if (device.TryGetFeatureValue(CommonUsages.devicePosition, out Vector3 localPosition))
            hand.localPosition = localPosition;
        if (device.TryGetFeatureValue(CommonUsages.deviceRotation, out Quaternion localRotation))
            hand.localRotation = localRotation;

        bool pressed = device.TryGetFeatureValue(CommonUsages.triggerButton, out bool trigger) && trigger;
        Vector3 worldVelocity = (hand.position - previousPosition) / Mathf.Max(Time.deltaTime, 0.001f);
        if (pressed && !wasPressed && worldVelocity.magnitude >= minimumKickSpeed)
            TryKick(hand.position, worldVelocity);
        previousPosition = hand.position;
        wasPressed = pressed;
    }

    private void TryKick(Vector3 contact, Vector3 velocity)
    {
        if (balls == null) return;
        foreach (OneTouchBall ball in balls)
        {
            if (ball == null || Vector3.Distance(contact, ball.transform.position) > kickReach) continue;

            Vector3 direction = velocity.normalized + Vector3.up * 0.12f;
            SphereCollider sphere = ball.GetComponent<SphereCollider>();
            float radius = sphere != null
                ? sphere.radius * Mathf.Max(ball.transform.lossyScale.x,
                    ball.transform.lossyScale.y, ball.transform.lossyScale.z)
                : 0.11f;
            Vector3 fromBallToFoot = (contact - ball.transform.position).normalized;
            Vector3 surfaceContact = ball.transform.position + fromBallToFoot * radius;

            ball.Kick(direction, Mathf.Clamp(velocity.magnitude * kickPower, 0.5f, 18f),
                surfaceContact);
            break;
        }
    }
}