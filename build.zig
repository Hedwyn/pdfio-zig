//! Builds the Zig bindings for PDFIO.
//! date: 07.01.2025
//! author: Baptiste Pestourie
const std = @import("std");

// The markdown2Pdf example in pdfio requires extra sources/headers
// and has to be treated as an edge case
// All other examples are a single file, without extra headers
const md2pdf_example = "md2pdf";

// the standalone examples provided by pdfio library
const examples = &.{
    "pdfioinfo",
    "code128",
    "image2pdf",
    "pdf2text",
    "pdfiomerge",
    md2pdf_example,
};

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
    // pdfio requires `zlib`.
    // For now always using the system one.
    // We can allow later to build it from source and link statically
    lib.linkSystemLibrary("z");

    // see usage below
    const examples_step = b.step("examples", "Run examples");
    b.default_step.dependOn(examples_step);

    inline for (examples) |example_name| {
        const is_md2pdf = std.mem.eql(u8, example_name, md2pdf_example);
        const entrypoint_path = "pdfio/examples/" ++ example_name ++ ".c";
        const example_mod = b.createModule(.{
            // .root_source_file = path,
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        });
        // header files
        example_mod.addIncludePath(.{ .cwd_relative = "pdfio" });
        example_mod.addIncludePath(.{ .cwd_relative = "pdfio/ttf" });
        if (is_md2pdf) {
            example_mod.addIncludePath(.{ .cwd_relative = "pdfio/examples/mmd.h" });
        }

        // source files
        example_mod.addCSourceFiles(.{
            .files = &.{
                entrypoint_path,
            },
        });
        if (is_md2pdf) {
            example_mod.addCSourceFiles(.{
                .files = &.{
                    "pdfio/examples/mmd.c",
                },
            });
        }
        const example = b.addExecutable(.{
            .name = example_name,
            .root_module = example_mod,
        });
        // linking 3rd party + pdfio deps
        lib.linkSystemLibrary("z");
        example.linkLibrary(lib);
        // CLI options:
        // * zig build examples: build all examples without running
        // * zig build {example_name}: builds AND runs `example_name` (only)
        const run_example_step = b.step(example_name, "Run " ++ example_name);
        const example_run = b.addRunArtifact(example);
        const example_install = b.addInstallArtifact(example, .{});
        examples_step.dependOn(&example_install.step);
        run_example_step.dependOn(&example_run.step);
        if (b.args) |args| {
            example_run.addArgs(args);
        }
    }
    b.installArtifact(lib);
}
