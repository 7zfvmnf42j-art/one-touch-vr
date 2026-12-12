#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class OneTouchSceneBuilder
{
    [MenuItem("ONE TOUCH/Build Training Scene")]
    public static void BuildTrainingScene()
    {
        if (!AssetDatabase.IsValidFolder("Assets/Scenes"))
            AssetDatabase.CreateFolder("Assets", "Scenes");

        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        scene.name = "TrainingGround";

        Material grass = MakeMaterial(new Color(0.055f, 0.29f, 0.12f));
        Material white = MakeMaterial(Color.white);
        Material blue = MakeMaterial(new Color(0.12f, 0.42f, 0.95f));
        Material orange = MakeMaterial(new Color(1f, 0.38f, 0.08f));

        var ground = GameObject.CreatePrimitive(PrimitiveType.Cube);
        ground.name = "Pitch";
        ground.transform.position = new Vector3(0, -0.15f, 0);
        ground.transform.localScale = new Vector3(30, 0.3f, 20);
        ground.GetComponent<Renderer>().sharedMaterial = grass;

        CreatePitchMarkings(white);
        CreateGoal("BlueGoal", new Vector3(0, 1.2f, 9.5f), 0, blue, white);
        CreateGoal("OrangeGoal", new Vector3(0, 1.2f, -9.5f), 1, orange, white);

        var ball = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        ball.name = "MatchBall";
        ball.transform.position = new Vector3(0, 0.11f, 0);
        ball.transform.localScale = Vector3.one * 0.22f;
        ball.GetComponent<Renderer>().sharedMaterial = white;
        var ballBody = ball.AddComponent<Rigidbody>();
        ballBody.mass = 0.43f;
        ballBody.collisionDetectionMode = CollisionDetectionMode.ContinuousDynamic;
        ball.AddComponent<OneTouchBall>();

        var manager = new GameObject("MatchSystems");
        var scoreboard = manager.AddComponent<OneTouchScoreboard>();\n        var matchAudio = manager.AddComponent<OneTouchAudio>();\n        matchAudio.Configure(ball.GetComponent<OneTouchBall>());
        var trainingMode = manager.AddComponent<OneTouchTrainingMode>();
        trainingMode.Configure(ball.GetComponent<OneTouchBall>(), scoreboard);

        Camera head = CreatePlayerRig();
        var scoreObject = new GameObject("VR Score Display");
        scoreObject.transform.SetParent(head.transform, false);
        scoreObject.transform.localPosition = new Vector3(0, -0.32f, 2.2f);
        scoreObject.transform.localRotation = Quaternion.Euler(0, 180, 0);
        var scoreText = scoreObject.AddComponent<TextMesh>();
        scoreText.text = "BLUE  0   -   0  ORANGE";
        scoreText.fontSize = 48;
        scoreText.characterSize = 0.035f;
        scoreText.anchor = TextAnchor.MiddleCenter;
        scoreText.alignment = TextAlignment.Center;
        scoreText.color = Color.white;
        scoreText.font = Resources.GetBuiltinResource<Font>("Arial.ttf");
        scoreboard.SetDisplay(scoreText);

        var light = new GameObject("Sun");
        var directional = light.AddComponent<Light>();
        directional.type = LightType.Directional;
        directional.intensity = 1.2f;
        light.transform.rotation = Quaternion.Euler(50, -30, 0);

        RenderSettings.ambientLight = new Color(0.55f, 0.58f, 0.62f);
        EditorSceneManager.SaveScene(scene, "Assets/Scenes/TrainingGround.unity");
        EditorBuildSettings.scenes = new[]
        {
            new EditorBuildSettingsScene("Assets/Scenes/TrainingGround.unity", true)
        };
        AssetDatabase.Refresh();
        Debug.Log("ONE TOUCH training scene created and added as the active build scene. Configure OpenXR for Android before building for Quest.");
    }

    private static Camera CreatePlayerRig()
    {
        var rig = new GameObject("ONE TOUCH XR Player");
        rig.transform.position = new Vector3(0, 0, -3);
        var controller = rig.AddComponent<CharacterController>();
        controller.height = 1.7f;
        controller.radius = 0.22f;
        controller.center = new Vector3(0, 0.85f, 0);

        var head = new GameObject("Main Camera");
        head.tag = "MainCamera";
        head.transform.SetParent(rig.transform, false);
        head.transform.localPosition = new Vector3(0, 1.65f, 0);
        Camera camera = head.AddComponent<Camera>();
        camera.nearClipPlane = 0.05f;
        camera.farClipPlane = 150f;
        head.AddComponent<AudioListener>();

        Transform left = CreateTrackedHand(rig.transform, "Left Virtual Foot", new Vector3(-0.2f, 0.55f, 0.35f));
        Transform right = CreateTrackedHand(rig.transform, "Right Virtual Foot", new Vector3(0.2f, 0.55f, 0.35f));

        var player = rig.AddComponent<OneTouchVRPlayer>();
        var so = new SerializedObject(player);
        so.FindProperty("headCamera").objectReferenceValue = camera;
        so.FindProperty("leftHand").objectReferenceValue = left;
        so.FindProperty("rightHand").objectReferenceValue = right;
        so.ApplyModifiedPropertiesWithoutUndo();
        return camera;
    }

    private static void CreatePitchMarkings(Material material)
    {
        CreateLine("Halfway Line", new Vector3(-15, 0.012f, 0), new Vector3(15, 0.012f, 0), material, 0.045f);
        CreateLine("Near Touchline", new Vector3(-15, 0.012f, -10), new Vector3(15, 0.012f, -10), material, 0.045f);
        CreateLine("Far Touchline", new Vector3(-15, 0.012f, 10), new Vector3(15, 0.012f, 10), material, 0.045f);
        CreateLine("Left Goal Line", new Vector3(-15, 0.012f, -10), new Vector3(-15, 0.012f, 10), material, 0.045f);
        CreateLine("Right Goal Line", new Vector3(15, 0.012f, -10), new Vector3(15, 0.012f, 10), material, 0.045f);
        CreateCircle("Centre Circle", Vector3.zero, 2f, material);
        CreateCircle("Centre Spot", new Vector3(0, 0.018f, 0), 0.09f, material);
        CreatePenaltyArea("North Penalty Area", 7.2f, material);
        CreatePenaltyArea("South Penalty Area", -7.2f, material);
    }

    private static void CreatePenaltyArea(string name, float z, Material material)
    {
        float innerZ = z > 0 ? z - 2.8f : z + 2.8f;
        float outerZ = z > 0 ? z + 2.8f : z - 2.8f;
        CreateLine(name + " Front", new Vector3(-5, 0.014f, innerZ), new Vector3(5, 0.014f, innerZ), material, 0.04f);
        CreateLine(name + " Left", new Vector3(-5, 0.014f, innerZ), new Vector3(-5, 0.014f, outerZ), material, 0.04f);
        CreateLine(name + " Right", new Vector3(5, 0.014f, innerZ), new Vector3(5, 0.014f, outerZ), material, 0.04f);
    }

    private static void CreateCircle(string name, Vector3 centre, float radius, Material material)
    {
        var points = new Vector3[65];
        for (int i = 0; i < points.Length; i++)
        {
            float angle = i / 64f * Mathf.PI * 2f;
            points[i] = centre + new Vector3(Mathf.Cos(angle) * radius, 0.015f, Mathf.Sin(angle) * radius);
        }
        var go = new GameObject(name);
        var line = go.AddComponent<LineRenderer>();
        line.positionCount = points.Length;
        line.SetPositions(points);
        line.loop = false;
        line.useWorldSpace = true;
        line.startWidth = 0.04f;
        line.endWidth = 0.04f;
        line.material = material;
    }

    private static void CreateLine(string name, Vector3 start, Vector3 end, Material material, float width)
    {
        var go = new GameObject(name);
        var line = go.AddComponent<LineRenderer>();
        line.positionCount = 2;
        line.SetPosition(0, start);
        line.SetPosition(1, end);
        line.useWorldSpace = true;
        line.startWidth = width;
        line.endWidth = width;
        line.material = material;
    }

    private static Transform CreateTrackedHand(Transform parent, string objectName, Vector3 startPosition)
    {
        var hand = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        hand.name = objectName;
        hand.transform.SetParent(parent, false);
        hand.transform.localPosition = startPosition;
        hand.transform.localScale = Vector3.one * 0.13f;
        hand.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.95f, 0.72f, 0.35f));
        Object.DestroyImmediate(hand.GetComponent<Collider>());
        return hand.transform;
    }

    private static void CreateGoal(string name, Vector3 position, int teamId, Material teamMaterial, Material frameMaterial)
    {
        var root = new GameObject(name);
        root.transform.position = position;
        var trigger = root.AddComponent<BoxCollider>();
        trigger.isTrigger = true;
        trigger.size = new Vector3(4.5f, 2.4f, 1.2f);
        root.AddComponent<OneTouchGoal>().ConfigureTeam(teamId);
        CreatePost(root.transform, new Vector3(-2.25f, 1.2f, 0), new Vector3(0.12f, 2.4f, 0.12f), frameMaterial);
        CreatePost(root.transform, new Vector3(2.25f, 1.2f, 0), new Vector3(0.12f, 2.4f, 0.12f), frameMaterial);
        CreatePost(root.transform, new Vector3(0, 2.4f, 0), new Vector3(4.5f, 0.12f, 0.12f), frameMaterial);
        CreatePost(root.transform, new Vector3(0, 1.2f, 0.62f), new Vector3(4.5f, 0.04f, 0.04f), teamMaterial);
        CreatePost(root.transform, new Vector3(-2.25f, 1.2f, 0.62f), new Vector3(0.04f, 2.4f, 0.04f), teamMaterial);
        CreatePost(root.transform, new Vector3(2.25f, 1.2f, 0.62f), new Vector3(0.04f, 2.4f, 0.04f), teamMaterial);
    }

    private static void CreatePost(Transform parent, Vector3 localPosition, Vector3 localScale, Material material)
    {
        var post = GameObject.CreatePrimitive(PrimitiveType.Cube);
        post.name = "GoalFrame";
        post.transform.SetParent(parent, false);
        post.transform.localPosition = localPosition;
        post.transform.localScale = localScale;
        post.GetComponent<Renderer>().sharedMaterial = material;
    }

    private static Material MakeMaterial(Color color)
    {
        var shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null) shader = Shader.Find("Standard");
        var material = new Material(shader);
        material.color = color;
        return material;
    }
}
#endif
