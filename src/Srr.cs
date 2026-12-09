using System;
using UnityEngine;

namespace ScattererReflectionRange
{
    /// <summary>
    /// Расширяет дальнюю плоскость камеры зонда отражений Scatterer до дальней плоскости основной камеры масштабируемого пространства
    /// перед каждой отрисовкой этой камеры. Исходное значение не возвращается: Scatterer сам копирует в неё настройки камеры зонда KSP
    /// перед каждой отрисовкой зонда.
    /// </summary>
    [KSPAddon(KSPAddon.Startup.Instantly, true)]
    public sealed class Srr : MonoBehaviour
    {
        // Имя камеры зонда отражений Scatterer для масштабируемого пространства.
        private const string ProbeCameraName = "ScattererReflectionProbeScaledSpaceCamera";

        private Camera _probe;
        private bool _loggedWiden;
        private bool _warnedNothingToWiden;
        private bool _errored;

        private void Awake()
        {
            DontDestroyOnLoad(gameObject);
            Camera.onPreCull += OnPreCull;
        }

        private void OnDestroy()
        {
            Camera.onPreCull -= OnPreCull;
        }

        /// <summary>
        /// Наша ли камера: пока она не найдена — по целевой текстуре и имени, после — по ссылке; найденную запоминает.
        /// </summary>
        private bool IsProbe(Camera cam)
        {
            if (cam == null)
                return false;
            if (_probe != null)
                return cam == _probe;
            if (cam.targetTexture == null || cam.name != ProbeCameraName)
                return false;
            _probe = cam;
            return true;
        }

        private void OnPreCull(Camera cam)
        {
            try
            {
                if (!IsProbe(cam) || ScaledCamera.Instance == null || ScaledCamera.Instance.cam == null)
                    return;
                float mainFar = ScaledCamera.Instance.cam.farClipPlane;
                if (mainFar > cam.farClipPlane)
                {
                    if (!_loggedWiden)
                    {
                        _loggedWiden = true;
                        SrrLog.Info("reflection camera found, far " + cam.farClipPlane + " -> " + mainFar);
                    }
                    cam.farClipPlane = mainFar;
                }
                else if (mainFar < cam.farClipPlane && !_warnedNothingToWiden)
                {
                    _warnedNothingToWiden = true;
                    SrrLog.Warn("main scaled camera far " + mainFar + " is less than reflection camera far " + cam.farClipPlane + "; nothing to widen");
                }
            }
            catch (Exception e)
            {
                ReportError(e);
            }
        }

        private void ReportError(Exception e)
        {
            if (_errored)
                return;
            _errored = true;
            SrrLog.Error("unexpected error, further errors are suppressed: " + e);
        }
    }
}
