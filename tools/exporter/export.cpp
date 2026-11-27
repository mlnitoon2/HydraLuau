#include "sys/gfx/CompositionPose.h"
#include "sys/res/ResourceAEAnim.h"
#include <algorithm>
#include <cmath>
#include <functional>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <stdexcept>
using namespace sys::res;
using namespace sys::gfx;
struct Mat {
    double a = 1, b = 0, c = 0, d = 1, tx = 0, ty = 0;
    Mat operator*(const Mat &m) const {
        return {a * m.a + c * m.b, b * m.a + d * m.b,        a * m.c + c * m.d,
                b * m.c + d * m.d, a * m.tx + c * m.ty + tx, b * m.tx + d * m.ty + ty};
    }
};
Mat local(const LayerPose &p) {
    double rad = p.rotation * 3.141592653589793 / 180, cs = std::cos(rad), sn = std::sin(rad);
    Mat m{cs * p.scaleX / 100,
          sn * p.scaleX / 100,
          -sn * p.scaleY / 100,
          cs * p.scaleY / 100,
          p.x,
          p.y};
    m.tx -= m.a * p.anchorX + m.c * p.anchorY;
    m.ty -= m.b * p.anchorX + m.d * p.anchorY;
    return m;
}
std::string quote(const std::string &s) {
    std::string r = "\"";
    for (unsigned char c : s) {
        if (c == '"' || c == '\\') {
            r += '\\';
            r += c;
        } else if (c < 32) {
            const char *h = "0123456789abcdef";
            r += "\\u00";
            r += h[c >> 4];
            r += h[c & 15];
        } else
            r += c;
    }
    return r + "\"";
}
double safe(double x) {
    return std::isfinite(x) ? x : 0;
}
int main(int argc, char **argv) {
    try {
        if (argc != 3)
            throw std::runtime_error("usage: hydra_luau_export FILE FPS");
        int fps = std::stoi(argv[2]);
        if (fps < 1 || fps > 60)
            throw std::runtime_error("FPS must be 1..60");
        auto anim = ResourceAEAnim::Create(argv[1]);
        std::cout << std::setprecision(9) << "{";
        bool firstComp = true;
        for (const auto &comp : anim.comps) {
            double duration = std::max(0.0, safe(comp.duration()));
            if (duration > 600)
                throw std::runtime_error("composition exceeds 600 seconds");
            if (!firstComp)
                std::cout << ",";
            firstComp = false;
            std::cout << quote(comp.name) << ":{\"width\":" << comp.width
                      << ",\"height\":" << comp.height << ",\"fps\":" << fps
                      << ",\"duration\":" << duration << ",\"marker\":" << safe(comp.marker)
                      << ",\"frames\":[";
            int count = int(std::ceil(duration * fps)) + 1;
            for (int f = 0; f < count; ++f) {
                if (f)
                    std::cout << ",";
                std::cout << "[";
                bool firstDraw = true;
                std::vector<const AEComp *> stack;
                std::function<void(const AEComp &, float, Mat, double)> draw;
                draw = [&](const AEComp &c, float t, Mat outer, double alpha) {
                    if (stack.size() >= 32 ||
                        std::find(stack.begin(), stack.end(), &c) != stack.end())
                        return;
                    stack.push_back(&c);
                    std::vector<LayerPose> poses;
                    for (auto &layer : c.layers)
                        poses.push_back(evaluate(layer, t));
                    std::vector<Mat> mats(poses.size());
                    std::vector<double> opacity(poses.size());
                    std::vector<int> status(poses.size());
                    std::function<bool(size_t)> resolve = [&](size_t i) {
                        if (status[i])
                            return status[i] == 2;
                        status[i] = 1;
                        auto &p = poses[i];
                        int parent = -1;
                        if (p.parentIndex >= 0) {
                            for (size_t j = 0; j < poses.size(); ++j)
                                if (poses[j].order == p.parentIndex) {
                                    parent = int(j);
                                    break;
                                }
                        } else {
                            auto colon = p.parent.find(':');
                            if (colon != std::string::npos) {
                                auto name = p.parent.substr(colon + 1);
                                for (size_t j = 0; j < poses.size(); ++j)
                                    if (poses[j].name == name) {
                                        parent = int(j);
                                        break;
                                    }
                            }
                        }
                        if (parent >= 0 && !resolve(parent)) {
                            status[i] = 3;
                            return false;
                        }
                        mats[i] = (parent >= 0 ? mats[parent] : outer) * local(p);
                        opacity[i] = (parent >= 0 ? opacity[parent] : alpha) * p.opacity / 100;
                        status[i] = 2;
                        return true;
                    };
                    std::vector<size_t> order(poses.size());
                    std::iota(order.begin(), order.end(), 0);
                    std::stable_sort(order.begin(), order.end(), [&](auto x, auto y) {
                        return poses[x].order > poses[y].order;
                    });
                    for (auto i : order) {
                        if (!resolve(i) || opacity[i] <= 0)
                            continue;
                        auto &p = poses[i];
                        auto m = mats[i];
                        if (p.type == 2) {
                            if (p.imageIndex >= 0 && size_t(p.imageIndex) < anim.comps.size()) {
                                auto &child = anim.comps[p.imageIndex];
                                float ct;
                                if (CompositionPose::nestedTime(c.layers[i], child, t, ct))
                                    draw(child, ct, m, opacity[i]);
                            }
                            continue;
                        }
                        if (p.type == 4 || p.type == 5 || p.imageIndex < 0 ||
                            size_t(p.imageIndex) >= anim.images.size() ||
                            std::filesystem::path(p.name).extension() == ".psi")
                            continue;
                        auto path = anim.images[p.imageIndex].path;
                        if (path == "gfx/fx/particle_fire.png" ||
                            path == "gfx/fx/particle_puff.png")
                            continue;
                        if (std::filesystem::path(path).extension() == ".xml" &&
                            std::filesystem::path(path).parent_path().empty())
                            path = "xml_resources/" + path;
                        if (!firstDraw)
                            std::cout << ",";
                        firstDraw = false;
                        std::cout << "{\"path\":" << quote(path)
                                  << ",\"sprite\":" << quote(p.sprite) << ",\"a\":" << safe(m.a)
                                  << ",\"b\":" << safe(m.b) << ",\"c\":" << safe(m.c)
                                  << ",\"d\":" << safe(m.d) << ",\"tx\":" << safe(m.tx)
                                  << ",\"ty\":" << safe(m.ty) << ",\"opacity\":" << safe(opacity[i])
                                  << ",\"cropX\":" << safe(p.cropX)
                                  << ",\"cropY\":" << safe(p.cropY)
                                  << ",\"cropW\":" << safe(p.cropW)
                                  << ",\"cropH\":" << safe(p.cropH) << ",\"r\":" << p.rgb[0]
                                  << ",\"g\":" << p.rgb[1] << ",\"blue\":" << p.rgb[2] << "}";
                    }
                    stack.pop_back();
                };
                draw(comp, float(std::min(duration, double(f) / fps)), Mat{}, 100);
                std::cout << "]";
            }
            std::cout << "]}";
        }
        std::cout << "}\n";
    } catch (const std::exception &e) {
        std::cerr << e.what() << "\n";
        return 1;
    }
}
