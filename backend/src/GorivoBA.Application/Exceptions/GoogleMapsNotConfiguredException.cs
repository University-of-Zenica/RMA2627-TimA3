namespace GorivoBA.Application.Exceptions;

public sealed class GoogleMapsNotConfiguredException : InvalidOperationException
{
    public const string DefaultMessage = "Google Maps API ključ nije konfigurisan.";

    public GoogleMapsNotConfiguredException()
        : base(DefaultMessage)
    {
    }

    public GoogleMapsNotConfiguredException(string message)
        : base(message)
    {
    }
}
