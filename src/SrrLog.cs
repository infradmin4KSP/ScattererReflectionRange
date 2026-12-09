using System.Diagnostics;
using Debug = UnityEngine.Debug;

namespace ScattererReflectionRange
{
    /// <summary>
    /// Info пишется только в сборке Debug, Warn и Error — всегда.
    /// </summary>
    internal static class SrrLog
    {
        public const string Prefix = "[SRR] ";

        [Conditional("DEBUG")]
        public static void Info(string message)
        {
            Debug.Log(Prefix + message);
        }

        public static void Warn(string message)
        {
            Debug.LogWarning(Prefix + message);
        }

        public static void Error(string message)
        {
            Debug.LogError(Prefix + message);
        }
    }
}
