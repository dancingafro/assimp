-- assimp built by premake instead of its CMake scripts. Only the importers the
-- editor's model baker needs are compiled (OBJ, FBX, glTF 1/2, with Draco-compressed glTF meshes); exporters are off. The headers CMake would
-- configure (config.h, revision.h, zlib's zconf.h) are generated into the workspace's bin-int, outside this source tree.

local root = _SCRIPT_DIR
local gen = path.getabsolute(_MAIN_SCRIPT_DIR .. "/bin-int/vendor-gen/assimp")

AssimpIncludeDirs = { root .. "/include", gen .. "/include" }
-- The zlib and pugixml compiled into assimp.lib (real names). tmxlite builds against these instead of its own copies,
-- so the editor links one zlib and one pugixml.
AssimpZlibIncludeDirs = { gen .. "/zlib", root .. "/contrib/zlib" }
AssimpPugixmlIncludeDir = root .. "/contrib/pugixml/src"

local function writeIfChanged(file, content)
    if io.readfile(file) ~= content then
        os.mkdir(path.getdirectory(file))
        io.writefile(file, content)
    end
end

local function generateHeaders()
    local config = io.readfile(root .. "/include/assimp/config.h.in")
    config = config:gsub("#cmakedefine%s+([%w_]+)[^\n]*", "/* #undef %1 */")
    writeIfChanged(gen .. "/include/assimp/config.h", config)

    local major, minor, patch = io.readfile(root .. "/CMakeLists.txt"):match("PROJECT%(Assimp VERSION (%d+)%.(%d+)%.(%d+)")
    local values =
    {
        GIT_COMMIT_HASH = "0", GIT_BRANCH = "", ASSIMP_PACKAGE_VERSION = "0",
        ASSIMP_VERSION_MAJOR = major, ASSIMP_VERSION_MINOR = minor, ASSIMP_VERSION_PATCH = patch,
    }
    local revision = io.readfile(root .. "/include/assimp/revision.h.in"):gsub("@([%w_]+)@", function(name) return values[name] or "" end)
    writeIfChanged(gen .. "/include/assimp/revision.h", revision)

    writeIfChanged(gen .. "/zlib/zconf.h", io.readfile(root .. "/contrib/zlib/zconf.h.included"))

    -- What draco's CMake writes with DRACO_GLTF_BITSTREAM (the features glTF's KHR_draco_mesh_compression uses)
    writeIfChanged(gen .. "/draco/draco/draco_features.h", table.concat({
        "// GENERATED FILE -- DO NOT EDIT",
        "#ifndef DRACO_FEATURES_H_",
        "#define DRACO_FEATURES_H_",
        "#define DRACO_MESH_COMPRESSION_SUPPORTED",
        "#define DRACO_NORMAL_ENCODING_SUPPORTED",
        "#define DRACO_STANDARD_EDGEBREAKER_SUPPORTED",
        "#endif // DRACO_FEATURES_H_",
        "",
    }, "\n"))
end

-- Every importer assimp knows, minus the ones compiled below
local disabledImporters =
{
    "AMF", "3DS", "AC", "ASE", "ASSBIN", "B3D", "BVH", "COLLADA", "DXF", "CSM", "HMP", "IRRMESH", "IQM", "IRR",
    "LWO", "LWS", "M3D", "MD2", "MD3", "MD5", "MDC", "MDL", "NFF", "NDO", "OFF", "OGRE", "OPENGEX", "PLY",
    "MS3D", "COB", "BLEND", "IFC", "XGL", "Q3D", "Q3BSP", "RAW", "SIB", "SMD", "STL", "TERRAGEN", "3D", "USD",
    "X", "X3D", "3MF", "MMD", "C4D", "VRML",
}

project "assimp"
    kind "StaticLib"
    language "C++"
    cppdialect "C++17"
    staticruntime "on"
    warnings "Off"

    targetdir("%{wks.location}/bin/" .. outputdir .. "/%{prj.name}")
    objdir("%{wks.location}/bin-int/" .. outputdir .. "/%{prj.name}")

    generateHeaders()

    files
    {
        root .. "/include/assimp/**.h",
        root .. "/include/assimp/**.hpp",
        root .. "/include/assimp/**.inl",

        root .. "/code/Common/Assimp.cpp",
        root .. "/code/Common/DefaultLogger.cpp",
        root .. "/code/Common/Compression.cpp",
        root .. "/code/Common/BaseImporter.cpp",
        root .. "/code/Common/BaseProcess.cpp",
        root .. "/code/Common/PostStepRegistry.cpp",
        root .. "/code/Common/ImporterRegistry.cpp",
        root .. "/code/Common/DefaultIOStream.cpp",
        root .. "/code/Common/IOSystem.cpp",
        root .. "/code/Common/DefaultIOSystem.cpp",
        root .. "/code/Common/ZipArchiveIOSystem.cpp",
        root .. "/code/Common/Importer.cpp",
        root .. "/code/Common/SGSpatialSort.cpp",
        root .. "/code/Common/VertexTriangleAdjacency.cpp",
        root .. "/code/Common/SpatialSort.cpp",
        root .. "/code/Common/SceneCombiner.cpp",
        root .. "/code/Common/ScenePreprocessor.cpp",
        root .. "/code/Common/SkeletonMeshBuilder.cpp",
        root .. "/code/Common/StandardShapes.cpp",
        root .. "/code/Common/TargetAnimation.cpp",
        root .. "/code/Common/RemoveComments.cpp",
        root .. "/code/Common/Subdivision.cpp",
        root .. "/code/Common/scene.cpp",
        root .. "/code/Common/Bitmap.cpp",
        root .. "/code/Common/Version.cpp",
        root .. "/code/Common/CreateAnimMesh.cpp",
        root .. "/code/Common/simd.cpp",
        root .. "/code/Common/material.cpp",
        root .. "/code/Common/AssertHandler.cpp",
        root .. "/code/Common/Exceptional.cpp",
        root .. "/code/Common/Base64.cpp",
        root .. "/code/CApi/CInterfaceIOWrapper.cpp",
        root .. "/code/Geometry/GeometryUtils.cpp",
        root .. "/code/Material/MaterialSystem.cpp",
        root .. "/code/PostProcessing/*.cpp",

        root .. "/code/AssetLib/Obj/*.cpp",
        root .. "/code/AssetLib/FBX/*.cpp",
        root .. "/code/AssetLib/glTFCommon/*.cpp",
        root .. "/code/AssetLib/glTF/glTFImporter.cpp",
        root .. "/code/AssetLib/glTF2/glTF2Importer.cpp",

        root .. "/contrib/zlib/adler32.c",
        root .. "/contrib/zlib/compress.c",
        root .. "/contrib/zlib/crc32.c",
        root .. "/contrib/zlib/deflate.c",
        root .. "/contrib/zlib/gzclose.c",
        root .. "/contrib/zlib/gzlib.c",
        root .. "/contrib/zlib/gzread.c",
        root .. "/contrib/zlib/gzwrite.c",
        root .. "/contrib/zlib/inflate.c",
        root .. "/contrib/zlib/infback.c",
        root .. "/contrib/zlib/inftrees.c",
        root .. "/contrib/zlib/inffast.c",
        root .. "/contrib/zlib/trees.c",
        root .. "/contrib/zlib/uncompr.c",
        root .. "/contrib/zlib/zutil.c",
        root .. "/contrib/unzip/ioapi.c",
        root .. "/contrib/unzip/unzip.c",
        root .. "/contrib/pugixml/src/pugixml.cpp",

        -- Draco (glTF mesh compression); the encoder halves come along, unused
        root .. "/contrib/draco/src/draco/attributes/**.cc",
        root .. "/contrib/draco/src/draco/compression/**.cc",
        root .. "/contrib/draco/src/draco/core/**.cc",
        root .. "/contrib/draco/src/draco/mesh/**.cc",
        root .. "/contrib/draco/src/draco/metadata/**.cc",
        root .. "/contrib/draco/src/draco/point_cloud/**.cc",
    }

    -- Exporter halves of the importer folders
    removefiles
    {
        root .. "/contrib/draco/**_test.cc",
        root .. "/contrib/draco/src/draco/core/draco_test_utils.cc",
        root .. "/code/AssetLib/Obj/ObjExporter.cpp",
        root .. "/code/AssetLib/FBX/FBXExport*.cpp",
    }

    includedirs
    {
        gen .. "/include",
        gen .. "/zlib",
        gen .. "/draco",
        root .. "/contrib/draco/src",
        root .. "/include",
        root .. "/code",
        root,
        root .. "/contrib",
        root .. "/contrib/zlib",
        root .. "/contrib/unzip",
        root .. "/contrib/pugixml/src",
        root .. "/contrib/rapidjson/include",
        root .. "/contrib/utf8cpp/source",
        root .. "/contrib/openddlparser/include",
    }

    defines
    {
        "ASSIMP_BUILD_NO_EXPORT",
        "ASSIMP_ENABLE_DRACO",
        "OPENDDL_STATIC_LIBARY",
        "P2T_STATIC_EXPORTS",
        "RAPIDJSON_HAS_STDSTRING=1",
        "RAPIDJSON_NOMEMBERITERATORCLASS",
        "WIN32_LEAN_AND_MEAN",
        "UNICODE",
        "_UNICODE",
        "_CRT_SECURE_NO_WARNINGS",
        "_SCL_SECURE_NO_WARNINGS",
    }
    for _, name in ipairs(disabledImporters) do
        defines { "ASSIMP_BUILD_NO_" .. name .. "_IMPORTER" }
    end

    buildoptions { "/bigobj" }

    filter "system:windows"
        systemversion "latest"

    filter "configurations:Debug"
        runtime "Debug"
        symbols "on"

    filter "configurations:Release or configurations:Dist"
        runtime "Release"
        optimize "on"
