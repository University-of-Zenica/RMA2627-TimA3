namespace GorivoBA.Application.Exceptions;

public sealed class GoogleMapsRequestException : HttpRequestException
{
    public GoogleMapsRequestException(string message)
        : base(message)
    {
    }

    public GoogleMapsRequestException(string message, Exception innerException)
        : base(message, innerException)
    {
    }
}
