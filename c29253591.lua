--ドラグニティ－クーゼ
-- 效果：
-- 把这张卡作为同调素材的场合，不是「龙骑兵团」怪兽的同调召唤不能使用。
-- ①：把场上的这张卡作为同调素材的场合，可以把这张卡的等级当作4星使用。
-- ②：这张卡装备中的场合才能发动。这张卡特殊召唤。
function c29253591.initial_effect(c)
	-- 把这张卡作为同调素材的场合，不是「龙骑兵团」怪兽的同调召唤不能使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetValue(c29253591.synlimit)
	c:RegisterEffect(e1)
	-- ①：把场上的这张卡作为同调素材的场合，可以把这张卡的等级当作4星使用。（注：第15行e2:SetRange(LOCATION_MZONE)缺少EFFECT_FLAG_SINGLE_RANGE，范围限制不会生效，见id=3说明）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	-- 【脚本缺陷 YGO302】单卡永续效果 e2（EFFECT_TYPE_SINGLE + EFFECT_SYNCHRO_LEVEL）设置了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE。核实 ocgcore（effect.cpp 第64-69、148-153行），EFFECT_TYPE_SINGLE 仅在带有 EFFECT_FLAG_SINGLE_RANGE 时才会检查 in_range、STATUS_EFFECT_ENABLED 与场上表侧表示状态，因此此处 SetRange(LOCATION_MZONE) 实际上完全不会生效，可能偏离卡文「把场上的这张卡作为同调素材的场合」的限定并在非场上或无效状态判定时产生不一致。正确写法：为 e2 添加 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SYNCHRO_LEVEL)
	e2:SetValue(c29253591.slevel)
	c:RegisterEffect(e2)
	-- ②：这张卡装备中的场合才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(29253591,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTarget(c29253591.sptg)
	e3:SetOperation(c29253591.spop)
	c:RegisterEffect(e3)
end
-- 定义同调素材限制值函数：若目标同调怪兽卡名不含「龙骑兵团」(0x29)，则返回true禁止将此卡作为素材
function c29253591.synlimit(e,c)
	if not c then return false end
	return not c:IsSetCard(0x29)
end
-- 定义同调等级调整值函数：将当前等级打包到低16位、替代等级4打包到高16位，使同调召唤时可选择原等级或4星
function c29253591.slevel(e,c)
	-- 使用aux.GetCappedLevel获取此卡当前受安全上限约束的等级
	local lv=aux.GetCappedLevel(e:GetHandler())
	return (4<<16)+lv
end
-- 定义②效果的发动检查：确认自己怪兽区有空位、此卡处于装备状态（GetEquipTarget非空）且可以被特殊召唤
function c29253591.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要/额外怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:GetEquipTarget() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的特殊召唤操作信息（目标为这张卡自身）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义②效果的处理逻辑：若此卡仍与当前效果关联，则将其表侧表示特殊召唤到自己场上
function c29253591.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
