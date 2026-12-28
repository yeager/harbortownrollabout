// Offline adapter for the pinned Firing Order Studio. No runtime dependency.
#define FIRING_ORDER_NO_APP
#include "firing-order.cpp"

// Feed an existing non-piston sound into Studio's mechanical channel.
struct Drive {
    EngineSpec spec;
    bool inCabin = false;
    double road = 0, wind = 0, hissDelta[3]{}, hissBlend = 0;
    void airflow(int, double& left, double& right) { left = right = 0; }
    bool startSounds() const { return false; }
    std::vector<float> pcm;
    size_t cursor = 0;
    void step(double& left, double& right, double& intake, double& mechanical) {
        left = right = intake = 0;
        mechanical = pcm[cursor++ % pcm.size()];
    }
};

int main(int argc, char** argv) {
    if (argc != 5) return 1;
    const int preset = std::stoi(argv[1]);
    const int rpm = std::stoi(argv[2]);
    const double load = std::stod(argv[3]);
    const std::string mode = argv[4];
    Studio studio;
    std::vector<float> out(48000 * 9 * 2);
    if (!preset) {
        Drive drive;
        drive.pcm.resize(rpm);
        if (!rpm || fread(drive.pcm.data(), sizeof(float), rpm, stdin) != drive.pcm.size()) return 2;
        studio.render(drive, out.data(), out.size() / 2);
    } else {
        auto spec = makeEngines().at(preset - 1);
        Engine engine(spec);
        if (mode == "starter") {
            engine.start();
        } else {
            engine.warmStart();
            if (mode == "shutdown") {
                studio.render(engine, out.data(), 48000);
                engine.toggleIgnition();
            } else {
                engine.hold(rpm, load);
            }
        }
        studio.render(engine, out.data(), out.size() / 2);
    }
    return fwrite(out.data(), sizeof(float), out.size(), stdout) != out.size();
}
