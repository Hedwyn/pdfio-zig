//! Builds the Zig bindings for PDFIO.
//! date: 07.01.2025
//! author: Baptiste Pestourie
const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_module = b.createModule(.{
        .root_source_file = b.path("src/bindings.zig"),
        .target = target,
        .optimize = optimize,
    });

    const lib = b.addLibrary(.{
        .name = "pdfio",
        .root_module = root_module,
    });

    lib.addIncludePath(.{ .cwd_relative = "pdfio" });
    lib.addIncludePath(.{ .cwd_relative = "pdfio/ttf" });

    lib.addCSourceFiles(.{
        .files = &.{
            "pdfio/pdfio-aes.c",
            "pdfio/pdfio-common.c",
            "pdfio/pdfio-crypto.c",
            "pdfio/pdfio-file.c",
            "pdfio/pdfio-object.c",
            "pdfio/pdfio-rc4.c",
            "pdfio/pdfio-stream.c",
            "pdfio/pdfio-token.c",
            "pdfio/pdfio-array.c",
            "pdfio/pdfio-content.c",
            "pdfio/pdfio-dict.c",
            "pdfio/pdfio-md5.c",
            "pdfio/pdfio-page.c",
            "pdfio/pdfio-sha256.c",
            "pdfio/pdfio-string.c",
            "pdfio/pdfio-value.c",
        },
    });
    lib.addCSourceFiles(.{
        .files = &.{
            "pdfio/ttf/ttf-cache.c",
            "pdfio/ttf/ttf-file.c",
        },
    });

    lib.linkLibC();
    // TODO: allow compiling as standalone,
    // requires adding zlib as submodule
    lib.linkSystemLibrary("z");
    b.installArtifact(lib);
}
