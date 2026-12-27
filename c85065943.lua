--聖アザミナ
-- 效果：
-- 6星以上的融合怪兽＋6星以上的同调怪兽
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，对方不能把这张卡以及对方的场上·墓地·除外状态的卡作为效果的对象，自己受到的战斗伤害由对方代受。
-- ②：这张卡融合召唤的自己·对方回合才能发动。从卡组·额外卡组把1只9星以下的「蓟花」怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册融合召唤手续与苏生限制，并注册①的取对象抗性与战斗伤害反射永续效果，以及②的特殊召唤诱发即时效果。
function s.initial_effect(c)
	-- 添加融合召唤手续：指定满足mfilter1的6星以上融合怪兽与满足mfilter2的6星以上同调怪兽各1只作为融合素材。
	aux.AddFusionProcFun2(c,s.mfilter1,s.mfilter2,true)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，对方不能把这张卡以及对方的场上·墓地·除外状态的卡作为效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设置效果标志使该取对象限制也适用于里侧表示的卡。【脚本缺陷/YGO317】在ocgcore的card::is_capable_be_effect_target中，EFFECT_CANNOT_BE_EFFECT_TARGET会经由filter_effect受目标卡自身抗性过滤；此处缺少EFFECT_FLAG_IGNORE_IMMUNE，导致对方拥有“不受效果影响”（全抗）的怪兽无法适用本限制，对方反而能将其作为效果对象，违背卡文对对方玩家取对象的禁止；应改为e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)。
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED)
	e1:SetTarget(s.efftg)
	-- 设置取对象抗性判断值：使用aux.tgoval，仅禁止对方玩家以这些卡作为效果对象。
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- ①：自己受到的战斗伤害由对方代受。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(1,0)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡融合召唤的自己·对方回合才能发动。从卡组·额外卡组把1只9星以下的「蓟花」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
s.material_type=TYPE_SYNCHRO
-- 融合素材过滤函数1：筛选等级6以上且作为融合素材视为融合怪兽的卡。
function s.mfilter1(c)
	return c:IsLevelAbove(6) and c:IsFusionType(TYPE_FUSION)
end
-- 融合素材过滤函数2：筛选等级6以上且作为融合素材视为同调怪兽的卡。
function s.mfilter2(c)
	return c:IsLevelAbove(6) and c:IsFusionType(TYPE_SYNCHRO)
end
-- ①效果适用对象过滤函数：只适用这张卡本身，或对方控制的卡。
function s.efftg(e,c)
	return c==e:GetHandler() or c:GetControler()~=e:GetHandlerPlayer()
end
-- ②效果发动条件：检查这张卡是以融合召唤方式出场的，且处于其特殊召唤的当回合。
function s.spcon(e,tp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
		and e:GetHandler():IsStatus(STATUS_SPSUMMON_TURN)
end
-- ②效果特招过滤函数：筛选卡组或额外卡组中9星以下、可特殊召唤且对应区域有空位的「蓟花」（0x1bc）怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1bc) and c:IsLevelBelow(9)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 若怪兽在卡组中，检查自己主要怪兽区是否至少有1个空位。
		and (c:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp)>0
			-- 若怪兽在额外卡组中，检查自己场上是否有可用于特殊召唤该额外卡组怪兽的空位。
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ②效果目标判定：检查卡组或额外卡组是否存在符合条件的「蓟花」怪兽并设置特招操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认卡组或额外卡组中存在至少1只符合spfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己卡组或额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- ②效果处理：从自己卡组或额外卡组选择1只符合条件的「蓟花」怪兽特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组或额外卡组选择1只符合spfilter条件的9星以下「蓟花」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将选中的「蓟花」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
