using UnityEngine;

/// <summary>
/// First-pass match audio. All clips are generated at runtime so the prototype
/// works without downloading third-party audio. Replace the generated clips
/// with recorded stadium/ball Foley in the AudioClip fields for final realism.
/// </summary>
public class OneTouchAudio : MonoBehaviour
{
    [Header("Optional recorded replacements")]
    [SerializeField] private AudioClip kickClip;
    [SerializeField] private AudioClip bounceClip;
    [SerializeField] private AudioClip goalClip;
    [SerializeField] private AudioClip whistleClip;
    [SerializeField] private AudioClip crowdLoop;

    private AudioSource effects;
    private AudioSource crowd;
    private OneTouchBall ball;

    public void Configure(OneTouchBall matchBall)
    {
        ball = matchBall;
    }

    private void Awake()
    {
        effects = gameObject.AddComponent<AudioSource>();
        effects.playOnAwake = false;
        effects.spatialBlend = 0f;
        effects.dopplerLevel = 0f;

        crowd = gameObject.AddComponent<AudioSource>();
        crowd.playOnAwake = false;
        crowd.loop = true;
        crowd.spatialBlend = 0f;
        crowd.volume = 0.10f;
        crowd.clip = crowdLoop != null ? crowdLoop : MakeCrowdBed();
        crowd.Play();

        if (kickClip == null) kickClip = MakeImpact(0.13f, 105f, 0.34f);
        if (bounceClip == null) bounceClip = MakeImpact(0.10f, 78f, 0.25f);
        if (goalClip == null) goalClip = MakeCheer(1.8f);
        if (whistleClip == null) whistleClip = MakeWhistle(0.72f);
    }

    private void OnEnable() => OneTouchGoal.GoalScored += OnGoal;
    private void OnDisable() => OneTouchGoal.GoalScored -= OnGoal;

    public void PlayKick(float strength)
    {
        Play(kickClip, Mathf.Lerp(0.45f, 1f, Mathf.Clamp01(strength / 18f)), Random.Range(0.94f, 1.06f));
    }

    public void PlayBounce(float impact)
    {
        if (impact < 0.7f) return;
        Play(bounceClip, Mathf.Clamp01(impact / 9f) * 0.8f, Random.Range(0.92f, 1.08f));
    }

    public void PlayWhistle()
    {
        Play(whistleClip, 0.8f, 1f);
    }

    private void OnGoal(int teamId)
    {
        Play(goalClip, 1f, Random.Range(0.97f, 1.03f));
        if (crowd != null) crowd.volume = 0.22f;
        CancelInvoke(nameof(SoftenCrowd));
        Invoke(nameof(SoftenCrowd), 3.5f);
    }

    private void SoftenCrowd()
    {
        if (crowd != null) crowd.volume = 0.10f;
    }

    private void Play(AudioClip clip, float volume, float pitch)
    {
        if (clip == null || effects == null) return;
        effects.pitch = pitch;
        effects.PlayOneShot(clip, volume);
    }

    private static AudioClip MakeImpact(float duration, float baseHz, float volume)
    {
        const int rate = 44100;
        int count = Mathf.CeilToInt(rate * duration);
        var data = new float[count];
        float phase = 0f;
        for (int i = 0; i < count; i++)
        {
            float t = i / (float)rate;
            float envelope = Mathf.Exp(-t * 29f);
            float frequency = baseHz * (1f - 0.38f * t / duration);
            phase += 2f * Mathf.PI * frequency / rate;
            float noise = Random.value * 2f - 1f;
            data[i] = (Mathf.Sin(phase) * 0.72f + noise * 0.28f) * envelope * volume;
        }
        return MakeClip("Generated ball impact", data, rate);
    }

    private static AudioClip MakeWhistle(float duration)
    {
        const int rate = 44100;
        int count = Mathf.CeilToInt(rate * duration);
        var data = new float[count];
        float phase = 0f;
        for (int i = 0; i < count; i++)
        {
            float t = i / (float)rate;
            float fade = Mathf.Min(1f, t * 35f) * Mathf.Min(1f, (duration - t) * 16f);
            phase += 2f * Mathf.PI * 2350f / rate;
            data[i] = (Mathf.Sin(phase) * 0.7f + Mathf.Sin(phase * 2.01f) * 0.18f) * fade * 0.22f;
        }
        return MakeClip("Generated referee whistle", data, rate);
    }

    private static AudioClip MakeCheer(float duration)
    {
        const int rate = 22050;
        int count = Mathf.CeilToInt(rate * duration);
        var data = new float[count];
        float low = 0f;
        for (int i = 0; i < count; i++)
        {
            float t = i / (float)rate;
            float rise = Mathf.Clamp01(t * 5f);
            float fade = Mathf.Clamp01((duration - t) * 0.8f);
            float noise = Random.value * 2f - 1f;
            low = Mathf.Lerp(low, noise, 0.035f);
            float voices = low * 0.55f + noise * 0.12f;
            float swell = 0.72f + 0.28f * Mathf.Sin(t * 8f);
            data[i] = voices * rise * fade * swell * 0.48f;
        }
        return MakeClip("Generated crowd cheer placeholder", data, rate);
    }

    private static AudioClip MakeCrowdBed()
    {
        const int rate = 11025;
        const int seconds = 8;
        int count = rate * seconds;
        var data = new float[count];
        float low = 0f;
        for (int i = 0; i < count; i++)
        {
            float noise = Random.value * 2f - 1f;
            low = Mathf.Lerp(low, noise, 0.012f);
            float swell = 0.8f + 0.2f * Mathf.Sin(i / (float)rate * 1.7f);
            data[i] = (low * 0.75f + noise * 0.08f) * swell * 0.18f;
        }
        return MakeClip("Generated stadium ambience placeholder", data, rate);
    }

    private static AudioClip MakeClip(string clipName, float[] samples, int sampleRate)
    {
        var clip = AudioClip.Create(clipName, samples.Length, 1, sampleRate, false);
        clip.SetData(samples, 0);
        return clip;
    }
}