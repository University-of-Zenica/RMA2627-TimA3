namespace GorivoBA.Infrastructure.Options;

public sealed class CijeneGorivaOptions
{
    public const string SectionName = "CijeneGoriva";

    public string BaseUrl { get; set; } = "https://www.cijenegoriva.ba";

    /// <summary>
    /// Javni API ne zahtijeva ključ. Polje ostaje prazno; partnerski feed nije dokumentovan na /za-agente.
    /// </summary>
    public string ApiKey { get; set; } = string.Empty;

    public int TimeoutSeconds { get; set; } = 30;

    public CijeneGorivaSyncOptions Sync { get; set; } = new();
}

public sealed class CijeneGorivaSyncOptions
{
    public bool Enabled { get; set; }

    public int IntervalHours { get; set; } = 24;

    public bool RunOnStartup { get; set; }
}
