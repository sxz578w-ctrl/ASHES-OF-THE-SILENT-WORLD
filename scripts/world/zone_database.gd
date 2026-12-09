extends RefCounted
class_name ZoneDatabase

const ZONES: Array[Dictionary] = [
    {"id": "forest", "name": "غابة الرماد", "description": "أشجار ميتة ومخيم مهجور وضباب كثيف.", "base": 8.0, "amplitude": 17.0},
    {"id": "marsh", "name": "مستنقع الصمت", "description": "ماء راكد وجذور وجسر مكسور وهواء سام.", "base": 1.2, "amplitude": 3.5},
    {"id": "village", "name": "قرية بلا أسماء", "description": "بيوت مهجورة وورش ومصابيح مكسورة.", "base": 6.0, "amplitude": 8.0},
    {"id": "coast", "name": "ساحل الضباب", "description": "شاطئ رمادي وقوارب متروكة ومنارة صامتة.", "base": 2.0, "amplitude": 8.0},
    {"id": "isle", "name": "جزيرة الرماد", "description": "معابد قديمة وتماثيل بلا وجوه.", "base": 12.0, "amplitude": 22.0},
    {"id": "ice", "name": "جبال الجليد", "description": "قمم قاسية وعواصف وبرد شديد.", "base": 34.0, "amplitude": 54.0},
    {"id": "tunnel", "name": "الأنفاق السفلية", "description": "ممرات معدنية ومصاعد وأبواب ضخمة.", "base": 8.0, "amplitude": 12.0},
    {"id": "heart", "name": "قلب الصمت", "description": "قاعة من الضوء الأبيض والرماد الأسود.", "base": 14.0, "amplitude": 23.0},
    {"id": "tower", "name": "برج الصمت", "description": "طوابق وذكريات وبوابة النهاية.", "base": 23.0, "amplitude": 28.0}
]

const REGION_EDGES: Array[float] = [336.0, 985.0, 1610.0, 2260.0, 2890.0, 3550.0, 4160.0, 4800.0]

static func region_index(world_x: float) -> int:
    for index in range(REGION_EDGES.size()):
        if world_x < REGION_EDGES[index]:
            return index
    return 8

static func region(world_x: float) -> Dictionary:
    return ZONES[region_index(world_x)]

static func region_name(world_x: float) -> String:
    return str(region(world_x).get("name", "غابة الرماد"))
