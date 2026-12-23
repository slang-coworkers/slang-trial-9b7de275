//TEST:SIMPLE(filecheck=CHECK):-target spirv -entry main -stage fragment -g2 -O0 -emit-spirv-directly

// Test that DebugFunction records for functions imported from a module reference the
// imported module's DebugCompilationUnit as their parent scope, and that the entry-point
// function references the entry-point file's compilation unit.

import shader_utils_module;

struct VertexOutput
{
    float4 position : SV_Position;
    float2 texCoord : TEXCOORD0;
}

[shader("fragment")]
float4 main(VertexOutput input) : SV_Target
{
    float2 uv = input.texCoord;
    float distanceFromCenter = calculateDistanceFromCenterModule(uv);
    float radialFade = createRadialFadeModule(uv, 0.7);
    float4 color = float4(
        uv.x * (1.0 - distanceFromCenter * 0.5),
        uv.y * radialFade,
        uv.x * uv.y,
        1.0
    );
    return color;
}

// The imported module's source and compilation unit.
// CHECK-DAG: [[MODULE_FILE:%[0-9]+]] = OpString "{{.*}}shader-utils-module.slang"
// CHECK-DAG: [[SOURCE_MODULE:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MODULE_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[CU_MODULE:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[SOURCE_MODULE]] %uint_{{[0-9]+}}

// The entry-point file's source and compilation unit.
// CHECK-DAG: [[MAIN_FILE:%[0-9]+]] = OpString "{{.*}}debug-function-compilation-unit-import.slang"
// CHECK-DAG: [[SOURCE_MAIN:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugSource [[MAIN_FILE]] %{{[0-9]+}}
// CHECK-DAG: [[CU_MAIN:%[0-9]+]] = OpExtInst %void %{{[0-9]+}} DebugCompilationUnit %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[SOURCE_MAIN]] %uint_{{[0-9]+}}

// Each imported function's DebugFunction must use the imported module's compilation
// unit as its parent scope (the operand after line and column), not the entry-point
// file's compilation unit.
// CHECK-DAG: [[DIST_NAME:%[0-9]+]] = OpString "calculateDistanceFromCenterModule"
// CHECK-DAG: OpExtInst %void %{{[0-9]+}} DebugFunction [[DIST_NAME]] {{%[0-9]+}} [[SOURCE_MODULE]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[CU_MODULE]] {{.*}}
// CHECK-DAG: [[FADE_NAME:%[0-9]+]] = OpString "createRadialFadeModule"
// CHECK-DAG: OpExtInst %void %{{[0-9]+}} DebugFunction [[FADE_NAME]] {{%[0-9]+}} [[SOURCE_MODULE]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[CU_MODULE]] {{.*}}

// The entry-point function keeps the entry-point file's compilation unit.
// CHECK-DAG: [[MAIN_NAME:%[0-9]+]] = OpString "main"
// CHECK-DAG: OpExtInst %void %{{[0-9]+}} DebugFunction [[MAIN_NAME]] {{%[0-9]+}} [[SOURCE_MAIN]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[CU_MAIN]] {{.*}}

// The imported module's global variable is scoped to the imported module's compilation
// unit too.
// CHECK-DAG: [[SCALE_NAME:%[0-9]+]] = OpString "moduleScale"
// CHECK-DAG: OpExtInst %void %{{[0-9]+}} DebugGlobalVariable [[SCALE_NAME]] {{%[0-9]+}} [[SOURCE_MODULE]] %uint_{{[0-9]+}} %uint_{{[0-9]+}} [[CU_MODULE]] {{.*}}
