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

        var ground = GameObject.CreatePrimitive(PrimitiveType.Cube);
        ground.name = "Pitch";
        ground.transform.position = new Vector3(0, -0.15f, 0);
        ground.transform.localScale = new Vector3(30, 0.3f, 20);
        ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.08f, 0.34f, 0.16f));

        CreateGoal("BlueGoal", new Vector3(0, 1.2f, 9.5f), 0);
        CreateGoal("OrangeGoal", new Vector3(0, 1.2f, -9.5f), 1);

        var ball = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        ball.name = "MatchBall";
        ball.transform.position = new Vector3(0, 0.22f, 0);
        ball.transform.localScale = Vector3.one * 0.22f;
        ball.GetComponent<Renderer>().sharedMaterial = MakeMaterial(Color.white);
        ball.AddComponent<Rigidbody>();
        ball.AddComponent<OneTouchBall>();

        var manager = new GameObject("MatchSystems");
        manager.AddComponent<OneTouchScoreboard>();

        var light = new GameObject("Sun");
        var directional = light.AddComponent<Light>();
        directional.type = LightType.Directional;
        directional.intensity = 1.2f;
        light.transform.rotation = Quaternion.Euler(50, -30, 0);

        RenderSettings.ambientLight = new Color(0.55f, 0.58f, 0.62f);
        var spawn = new GameObject("PlayerSpawn");
        spawn.transform.position = new Vector3(0, 0, -3);

        EditorSceneManager.SaveScene(scene, "Assets/Scenes/TrainingGround.unity");
        AssetDatabase.Refresh();
        Debug.Log("ONE TOUCH training scene created. Add an XR Origin before headset testing.");
    }

    private static void CreateGoal(string name, Vector3 position, int teamId)
    {
        var root = new GameObject(name);
        root.transform.position = position;

        var trigger = root.AddComponent<BoxCollider>();
        trigger.isTrigger = true;
        trigger.size = new Vector3(4.5f, 2.4f, 1.2f);
        root.AddComponent<OneTouchGoal>().ConfigureTeam(teamId);

        CreatePost(root.transform, new Vector3(-2.25f, 1.2f, 0), new Vector3(0.12f, 2.4f, 0.12f));
        CreatePost(root.transform, new Vector3(2.25f, 1.2f, 0), new Vector3(0.12f, 2.4f, 0.12f));
        CreatePost(root.transform, new Vector3(0, 2.4f, 0), new Vector3(4.5f, 0.12f, 0.12f));
    }

    private static void CreatePost(Transform parent, Vector3 localPosition, Vector3 localScale)
    {
        var post = GameObject.CreatePrimitive(PrimitiveType.Cube);
        post.name = "GoalFrame";
        post.transform.SetParent(parent, false);
        post.transform.localPosition = localPosition;
        post.transform.localScale = localScale;
        post.GetComponent<Renderer>().sharedMaterial = MakeMaterial(Color.white);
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
