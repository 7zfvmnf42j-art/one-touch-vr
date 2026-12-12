using UnityEngine;

[RequireComponent(typeof(Rigidbody), typeof(SphereCollider))]
public class OneTouchBall : MonoBehaviour
{
    [Header("Ball feel")]
    [SerializeField] private float maxSpeed = 24f;
    [SerializeField] private float spinDamping = 0.985f;
    [SerializeField] private float groundRollDamping = 0.995f;

    private Rigidbody body;\n    private OneTouchAudio matchAudio;

    public Rigidbody Body => body;

    private void Awake()
    {
        body = GetComponent<Rigidbody>();\n        matchAudio = FindFirstObjectByType<OneTouchAudio>();
        body.mass = 0.43f;
        body.interpolation = RigidbodyInterpolation.Interpolate;
        body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        body.maxAngularVelocity = 35f;
        body.linearDamping = 0.04f;
        body.angularDamping = 0.08f;
    }

    private void FixedUpdate()
    {
        if (body.linearVelocity.sqrMagnitude > maxSpeed * maxSpeed)
            body.linearVelocity = body.linearVelocity.normalized * maxSpeed;

        body.angularVelocity *= spinDamping;
        if (Mathf.Abs(body.linearVelocity.y) < 0.08f)
            body.linearVelocity = new Vector3(
                body.linearVelocity.x * groundRollDamping,
                body.linearVelocity.y,
                body.linearVelocity.z * groundRollDamping
            );
    }

    // Called by the future controller-foot interaction when a valid kick is detected.
    public void Kick(Vector3 direction, float power, Vector3 contactPoint)
    {
        if (direction.sqrMagnitude < 0.001f) return;
        body.AddForceAtPosition(direction.normalized * Mathf.Clamp(power, 0f, 18f),
            contactPoint, ForceMode.Impulse);
    }
}
