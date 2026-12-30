"""Render short, softly gated vehicle horns and a bicycle bell."""
import math
import sys
import struct
import wave
from pathlib import Path

RATE = 24000
AUDIO = Path(__file__).resolve().parents[1] / "audio"
# Each voice has its own tuning, overtone balance, attack and sustain.
VOICES = {
    "tuk_tuk": ((645,), (.61,.27,.12), .016, .29),
    "performance_4x4": ((335, 421), (.69,.22,.09), .028, .46),
    "motocross": ((732,), (.64,.24,.12), .012, .25),
    "trail_buggy": ((469,), (.59,.28,.13), .021, .37),
    "muscle_coupe": ((315, 393), (.61,.27,.12), .036, .53),
    "classic_pickup": ((362,), (.54,.33,.13), .034, .48),
    "trail_suv": ((367, 452), (.65,.25,.10), .03, .4),
    "grand_tourer": ((377, 473), (.75,.18,.07), .025, .41),
    "stainless_coupe": ((390, 491), (.67,.21,.12), .032, .37),
    "golf_cart": ((596,), (.72,.19,.09), .022, .32),
    "fait_pinna": ((498,), (.65,.24,.11), 0.021, 0.37),
    "renaud_tindra": ((521,), (.65,.24,.11), 0.023, 0.39),
    "toya_ylva": ((488, 593), (.65,.24,.11), 0.025, 0.40),
    "voksmark_glimt": ((446, 562), (.65,.24,.11), 0.027, 0.42),
    "pejo_tour": ((410, 507), (.65,.24,.11), 0.029, 0.43),
    "skova_otta": ((420, 530), (.65,.24,.11), 0.031, 0.45),
    "volva_sal": ((378, 481), (.65,.24,.11), 0.033, 0.47),
    "nissla_juni": ((453, 569), (.65,.24,.11), 0.035, 0.48),
    "dassa_dunge": ((395, 482), (.65,.24,.11), 0.037, 0.50),
    "citron_brygga": ((369, 457), (.65,.24,.11), 0.039, 0.51),
    "articulated_dumper": ((178, 224), (.58,.27,.11,.04), .070,.62),
    "doctor_suv": ((415, 518), (.64, .25, .11), .028, .48),
    "monster": ((140,190),(.44,.29,.17,.10),.080,.72),
    "vintage_car": ((300,),(.25,.30,.25,.15,.05),.055,.62),
    "classic_jeep": ((365,),(.44,.33,.16,.07),.055,.42),
    "luxury_car": ((275,340),(.73,.19,.08),.045,.58),
    "pickup": ((300,390),(.52,.28,.14,.06),.035,.52),
    "atv": ((590,),(.66,.25,.09),.018,.29),
    "mower": ((510,),(.79,.16,.05),.025,.32),
    "police_boat": ((185,370),(.68,.21,.08,.03),.065,.70),
    "heavy_truck": ((165,207),(.46,.29,.16,.09),.075,.65),
    "hooklift_truck": ((196,247),(.46,.32,.15,.07),.054,.58),
    "heavy_recovery": ((124,165),(.55,.24,.14,.07),.086,.72),
    "work_machine": ((285,),(.59,.25,.12,.04),.035,.42),
    "forklift": ((504,),(.77,.15,.08),.018,.29),
    "excavator": ((228,),(.48,.31,.16,.05),.038,.47),
    "van": ((350,440),(.64,.24,.12),.030,.46),
    "moped": ((690,),(.73,.20,.07),.016,.26),
    "tractor": ((270,360),(.53,.30,.17),.045,.50),
    "combine": ((310, 402),(.61,.26,.13),.04,.46),
    "ambulance": ((392, 494), (.68,.23,.09), .025,.56),
    "police": ((523, 659), (.56,.31,.13), .017,.36),
    "fire": ((146, 185, 220), (.41,.29,.18,.09,.03), .085,.75),
    "suv": ((330, 415), (.70,.19,.08,.03), .033,.48),
    "track_coupe": ((420, 510), (.51,.30,.14,.05), .019,.42),
    "raggarbil": ((311, 370), (.43,.31,.18,.08), .06,.64),
    "a_traktor": ((405,), (.52,.28,.14,.06), .022,.32),
    "sport_sedan": ((380,465),(.6,.3,.1),.03,.45),
    "classic_estate": ((365,),(.52,.3,.18),.04,.5),
    "classic_fastback": ((445,),(.58,.32,.1),.03,.36),
    "shopping_trike": ((760,),(.72,.20,.08),.018,.31),
    "electric_pickup": ((294,370),(.77,.17,.06),.039,.51),
    "scooter": ((1470,2332),(.94,.06),.006,.47),
    "electric_sedan": ((400,505),(.7,.2,.1),.025,.45),
    "snowmobile": ((610,),(.64,.27,.09),.018,.28),
    "city_bus": ((195,247),(.53,.34,.13),.055,.6),
    "taxi": ((466,), (.47,.30,.17,.06), .023,.38),
    "recovery": ((233,294), (.56,.29,.15), .055,.58),
    "motorboat": ((255, 510), (.77,.18,.05), .045,.64),
    "tram": ((694, 1731, 2818), (.95,.05), .008,1.05),
    "bicycle": ((990, 2534), (.88,.12), .005,.80),
    "police_suv": ((440, 552), (0.61, 0.26, 0.13), 0.022, 0.42),
    "compact_convertible": ((492, 619), (0.64, 0.26, 0.1), 0.02, 0.34),
    "wheel_loader": ((241,), (0.54, 0.28, 0.13, 0.05), 0.04, 0.5),
    "food_truck": ((385, 473), (0.62, 0.27, 0.11), 0.042, 0.5),
    "refuse_truck": ((187, 224), (0.58, 0.27, 0.11, 0.04), 0.064, 0.65),
    "rally_coupe": ((440, 525), (0.47, 0.35, 0.13, 0.05), 0.018, 0.38),
    "multum": ((510,), (0.65, 0.24, 0.11), 0.022, 0.34),
    "vovlo_434": ((290,), (0.5, 0.29, 0.15, 0.06), 0.045, 0.5),
    "family_estate": ((358, 437), (0.67, 0.23, 0.1), 0.03, 0.43),
    "tipper": ((209, 263), (0.56, 0.25, 0.13, 0.06), 0.06, 0.57),
    "bulldozer": ((204,), (0.51, 0.28, 0.15, 0.06), 0.045, 0.57),
    "gullwing": ((410, 502), (0.6, 0.27, 0.13), 0.027, 0.49),
    "asphalt_paver": ((327,), (0.66, 0.22, 0.12), 0.03, 0.36),
    "concrete_mixer": ((173, 217), (0.62, 0.25, 0.09, 0.04), 0.068, 0.66),
    "ladder_truck": ((136, 172, 211), (0.46, 0.29, 0.16, 0.09), 0.082, 0.72),
    "road_mill": ((226,), (0.58, 0.25, 0.13, 0.04), 0.034, 0.49),
    "road_marker": ((267, 348), (0.64, 0.25, 0.11), 0.036, 0.43),
    "vacuum_truck": ((201, 246), (0.48, 0.31, 0.15, 0.06), 0.058, 0.56),
    "snow_blower": ((302,), (0.55, 0.28, 0.12, 0.05), 0.034, 0.37),
    "timber_truck": ((152, 197), (0.5, 0.29, 0.15, 0.06), 0.08, 0.69),
    "concrete_pump": ((180, 231), (0.61, 0.25, 0.1, 0.04), 0.071, 0.63),
    "street_sweeper": ((390,), (0.68, 0.24, 0.08), 0.028, 0.32),
    "aventaro": ((455, 571), (0.68, 0.22, 0.1), 0.021, 0.39),
    "turbo_86": ((417, 487), (0.46, 0.31, 0.16, 0.07), 0.022, 0.44),
    "adrio_matrex": ((317, 401), (0.62, 0.24, 0.1, 0.04), 0.035, 0.52),
    "peterbild_379": ((117, 147), (0.61, 0.26, 0.09, 0.04), 0.096, 0.74),
    "chevray_g20": ((322, 386), (0.54, 0.29, 0.13, 0.04), 0.046, 0.53),
    "porsje_917": ((342,), (0.44, 0.33, 0.17, 0.06), 0.026, 0.31),
    "merseda_maybar": ((260, 328), (0.76, 0.18, 0.06), 0.049, 0.6),
    "bucket_truck": ((252, 319), (0.57, 0.3, 0.1, 0.03), 0.045, 0.47),
}

# Strike time and strength, body damping and extra damping per higher mode.
BELLS = {
    "tram": (((0., 1.), (.24, 1.)), 4.6, 1.25),
    "bicycle": (((0., .94), (.1697, .52)), 5.2, 4.5),
    "scooter": (((0., 1.),), 5.6, 5.4),
}


def bell(name, t, tones, weights, attack, duration):
    """Let the bell keep vibrating when the hammer strikes again."""
    ringing = 0.0
    strikes, damping, extra = BELLS[name]
    for start, strength in strikes:
        age = t - start
        if age <= 0:
            continue
        rise = .5 - .5 * math.cos(math.pi * min(age / attack, 1))
        for mode, hz in enumerate(tones):
            # Higher partials decay sooner than the body of the bell.
            decay = math.exp(-(damping + extra * mode) * age)
            ringing += strength * rise * decay * sum(
                weight * math.sin(math.tau * hz * h * age)
                for h, weight in enumerate(weights, 1))
    release = .5 - .5 * math.cos(math.pi * min((duration - t) / .073, 1))
    return release * ringing


selected = sys.argv[1:] or VOICES
for name in selected:
    tones, weights, attack, duration = VOICES[name]
    frames = bytearray()
    for i in range(round(RATE*duration)):
        t = i/RATE
        if name in BELLS:
            value = bell(name, t, tones, weights, attack, duration)
            envelope = 1.0
        else:
            envelope = min(1,t/attack,max(0,(duration-t)/.073))
            phase = t + .12/(math.tau*11)*(1-math.cos(math.tau*11*t)) if name=="vintage_car" else t
            value = sum(weight*math.sin(math.tau*hz*(h+1)*phase)
                        for hz in tones for h,weight in enumerate(weights))
        frames.extend(struct.pack("<h",round(19000*envelope*value/len(tones))))
    with wave.open(str(AUDIO/f"horn_{name}.wav"),"wb") as out:
        out.setparams((1,2,RATE,0,"NONE",""))
        out.writeframes(frames)
