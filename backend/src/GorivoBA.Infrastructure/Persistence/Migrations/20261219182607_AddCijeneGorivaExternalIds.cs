using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace GorivoBA.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCijeneGorivaExternalIds : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "ExternalId",
                table: "Stations",
                type: "character varying(250)",
                maxLength: 250,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ExternalId",
                table: "Cities",
                type: "character varying(80)",
                maxLength: 80,
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Stations_ExternalId",
                table: "Stations",
                column: "ExternalId",
                unique: true,
                filter: "\"ExternalId\" IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_Cities_ExternalId",
                table: "Cities",
                column: "ExternalId",
                unique: true,
                filter: "\"ExternalId\" IS NOT NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Stations_ExternalId",
                table: "Stations");

            migrationBuilder.DropIndex(
                name: "IX_Cities_ExternalId",
                table: "Cities");

            migrationBuilder.DropColumn(
                name: "ExternalId",
                table: "Stations");

            migrationBuilder.DropColumn(
                name: "ExternalId",
                table: "Cities");
        }
    }
}
