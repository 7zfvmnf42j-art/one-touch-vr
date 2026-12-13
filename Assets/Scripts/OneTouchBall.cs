using UnityEngine;

[RequireComponent(typeof(Rigidbody), typeof(SphereCollider))]
public class OneTouchBall : MonoBehaviour
{
    [Header("Ball feel")]
    [SerializeField] private float maxSpeed = 32f;
    [SerializeField] private float spinDamping = 0.992f;
    [SerializeField] private float groundRollDamping = 0.997f;
    [SerializeField] private float magnusStrength = 0.018f;
    [SerializeField] private float minimumMagnusSpeed = 1.5f;

    [Header("Contact")]
    [SerializeField] private float massKg = 0.43f;
    [SerializeField] private float bounce = 0.58f;
    [SerializeField] private float surfaceFriction = 0.28f;

    private Rigidbody body;
    private SphereCollider ballCollider;
    private bool grounded;

    public Rigidbody Body => body;

    private void Awake()
    {
        body = GetComponent<Rigidbody>();
        ballCollider = GetComponent<SphereCollider>();

        body.mass = massKg;
        body.useGravity = true;
        body.interpolation = RigidbodyInterpolation.Interpolate;
        body.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        body.maxAngularVelocity = 60f;
        body.linearDamping = 0.015f;
        body.angularDamping = 0.025f;

        // Use a runtime material so the project's shared physics material is untouched.
        PhysicsMaterial ballMaterial = new PhysicsMaterial("OneTouch Ball Runtime");
        ballMaterial.dynamicFriction = surfaceFriction;
        ballMaterial.staticFriction = surfaceFriction;
        ballMaterial.bounciness = bounce;
        ballMaterial.frictionCombine = PhysicsMaterialCombine.Average;
        ballMaterial.bounceCombine = PhysicsMaterialCombine.Maximum;
        ballCollider.material = ballMaterial;
    }

    private void FixedUpdate()
    {
        Vector3 velocity = body.linearVelocity;

        // Keep shots fast without making the ball feel artificially capped at normal speeds.
        if (velocity.sqrMagnitude > maxSpeed * maxSpeed)
        {
            body.linearVelocity = velocity.normalized * maxSpeed;
            velocity = body.linearVelocity;
        }

        // Magnus effect: side/back/top spin gently bends the flight path.
        if (velocity.magnitude >= minimumMagnusSpeed)
        {
            Vector3 magnus = Vector3.Cross(body.angularVelocity, velocity) * magnusStrength;
            body.AddForce(Vector3.ClampMagnitude(magnus, 3.5f), ForceMode.Acceleration);
        }

        body.angularVelocity *= spinDamping;

        // Only apply extra rolling resistance while touching the ground.
        // Airborne movement and natural bounces remain governed by Rigidbody physics.
        if (grounded && Mathf.Abs(velocity.y) < 0.12f)
        {
            Vector3 horizontal = new Vector3(velocity.x, 0f, velocity.z);
            body.linearVelocity = new Vector3(
                horizontal.x * groundRollDamping,
                velocity.y,
                horizontal.z * groundRollDamping
            );
        }
    }

    private void OnCollisionEnter(Collision collision) => UpdateGrounded(collision);
    private void OnCollisionStay(Collision collision) => UpdateGrounded(collision);

    private void OnCollisionExit(Collision collision)
    {
        grounded = false;
    }

    private void UpdateGrounded(Collision collision)
    {
        grounded = false;
        for (int i = 0; i < collision.contactCount; i++)
        {
            if (collision.GetContact(i).normal.y > 0.55f)
            {
                grounded = true;
                break;
            }
        }
    }

    // Called when a tracked controller-foot makes a valid contact with the ball.
    public void Kick(Vector3 direction, float power, Vector3 contactPoint)
    {
        if (direction.sqrMagnitude < 0.001f) return;

        Vector3 impulse = direction.normalized * Mathf.Clamp(power, 0f, 18f);
        body.AddForceAtPosition(impulse, contactPoint, ForceMode.Impulse);
        body.WakeUp();
    }

    // Useful for a controlled first touch or pass from another gameplay system.
    public void ApplyTouch(Vector3 impulse, Vector3 contactPoint)
    {
        body.AddForceAtPosition(Vector3.ClampMagnitude(impulse, 12f),
            contactPoint, ForceMode.Impulse);
        body.WakeUp();
    }
}