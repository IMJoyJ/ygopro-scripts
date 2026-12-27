--カオス・ウィッチ－混沌の魔女－
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个，发动的回合，自己不是光·暗属性的同调怪兽不能从额外卡组特殊召唤。
-- ①：把这张卡解放才能发动。在自己场上把2只「黑兽衍生物」（恶魔族·暗·2星·攻1000/守500）特殊召唤。
-- ②：这张卡从手卡·墓地除外的场合才能发动。在自己场上把2只「白兽衍生物」（天使族·调整·光·2星·攻500/守1000）特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册①②效果（共用同名卡1回合1次限制），并注册自定义活动计数器用于校验本回合是否从额外卡组特殊召唤过非光·暗属性同调怪兽。
function s.initial_effect(c)
	-- ①：把这张卡解放才能发动。在自己场上把2只「黑兽衍生物」（恶魔族·暗·2星·攻1000/守500）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost1)
	e1:SetTarget(s.sptg1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)
	-- ②：这张卡从手卡·墓地除外的场合才能发动。在自己场上把2只「白兽衍生物」（天使族·调整·光·2星·攻500/守1000）特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon2)
	e2:SetCost(s.spcost2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	-- 注册自定义特殊召唤活动计数器（以卡号 id 标识），按 s.counterfilter 记录本回合违规的额外卡组特殊召唤操作。【静态诊断 YGO346 / Info（防御性提示，常规实战无碍）】s.counterfilter 中判断 TYPE_SYNCHRO 与光·暗属性时未显式校验 c:IsFaceup()；按 OCG 裁定里侧特召的怪兽不具备公开种类/属性，但常规规则下额外卡组的同调怪兽几乎总是表侧特殊召唤，因此实战基本不受影响，若补充 c:IsFaceup() 会更严谨。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 定义活动计数器过滤函数：允许非额外卡组来源的特殊召唤，或从额外卡组特殊召唤的光·暗属性同调怪兽；返回 false 的特召会使计数器加1。
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA)
		or (c:IsType(TYPE_SYNCHRO) and c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK))
end
-- 定义①效果的代价函数：检查这张卡能否解放、解放后是否有至少2个怪兽区空位，且本回合未违规从额外卡组特召。
function s.spcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 确认这张卡可以被解放，且解放这张卡后自己怪兽区域至少有2个空位（Duel.GetMZoneCount(tp,c)>1）。
	if chk==0 then return c:IsReleasable() and Duel.GetMZoneCount(tp,c)>1
		-- 确认本回合自定义计数器为0（即未从额外卡组特殊召唤过光·暗属性同调以外的怪兽）。
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 将这张卡作为代价解放（REASON_COST）。
	Duel.Release(c,REASON_COST)
	-- 发动的回合，自己不是光·暗属性的同调怪兽不能从额外卡组特殊召唤。（注册①效果的誓约限制）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 向玩家 tp 注册持续到回合结束时的誓约效果，限制从额外卡组只能特殊召唤光·暗属性的同调怪兽。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制函数：禁止从额外卡组特殊召唤不属于“光或暗属性同调怪兽”的怪兽。
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA)
		and not (c:IsType(TYPE_SYNCHRO) and c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK))
end
-- 定义①效果的发动处理（Target）函数：检测青眼精灵龙的封锁效果及是否能特殊召唤黑兽衍生物，并登记操作信息。
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 确认玩家可以特殊召唤「黑兽衍生物」（恶魔族·暗·2星·攻1000/守500）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,1000,500,2,RACE_FIEND,ATTRIBUTE_DARK) end
	-- 登记当前连锁的衍生物生成操作信息：预计生成2只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 登记当前连锁的特殊召唤操作信息：预计特殊召唤2只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- 定义①效果的效果处理（Operation）函数：在未受青眼精灵龙封锁且有2个以上空位并满足特召条件时，在自己场上同时特殊召唤2只「黑兽衍生物」。
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 效果处理时再次确认自己怪兽区域至少有2个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 效果处理时再次确认玩家可以特殊召唤「黑兽衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,1000,500,2,RACE_FIEND,ATTRIBUTE_DARK) then
		for i=1,2 do
			-- 创建1只「黑兽衍生物」（卡号 id+o）。
			local token=Duel.CreateToken(tp,id+o)
			-- 将创建的衍生物以表侧表示进行分步特殊召唤（SpecialSummonStep）。
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 结束分步特殊召唤并统一触发相关召唤时点（SpecialSummonComplete）。
		Duel.SpecialSummonComplete()
	end
end
-- 定义②效果的发动条件函数：仅当这张卡是从手卡或墓地被除外时满足触发条件。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_HAND+LOCATION_GRAVE)
end
-- 定义②效果的代价函数：检查本回合未违规从额外卡组特召，并注册持续到回合结束时的誓约特殊召唤限制。
function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认本回合自定义计数器为0（即未从额外卡组特殊召唤过光·暗属性同调以外的怪兽）。
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 发动的回合，自己不是光·暗属性的同调怪兽不能从额外卡组特殊召唤。（注册②效果的誓约限制）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 向玩家 tp 注册持续到回合结束时的誓约效果，限制从额外卡组只能特殊召唤光·暗属性的同调怪兽。
	Duel.RegisterEffect(e1,tp)
end
-- 定义②效果的发动处理（Target）函数：检测青眼精灵龙封锁、至少2个怪兽区空位以及是否能特殊召唤白兽衍生物，并登记操作信息。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 确认自己怪兽区域至少有2个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 确认玩家可以特殊召唤「白兽衍生物」（天使族·调整·光·2星·攻500/守1000）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o*2,0,TYPES_TOKEN_MONSTER+TYPE_TUNER,500,1000,2,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 登记当前连锁的衍生物生成操作信息：预计生成2只衍生物（CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 登记当前连锁的特殊召唤操作信息：预计特殊召唤2只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- 定义②效果的效果处理（Operation）函数：在未受青眼精灵龙封锁且有2个以上空位并满足特召条件时，在自己场上同时特殊召唤2只「白兽衍生物」。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 效果处理时再次确认自己怪兽区域至少有2个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 效果处理时再次确认玩家可以特殊召唤「白兽衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o*2,0,TYPES_TOKEN_MONSTER+TYPE_TUNER,500,1000,2,RACE_FAIRY,ATTRIBUTE_LIGHT) then
		for i=1,2 do
			-- 创建1只「白兽衍生物」（卡号 id+o*2）。
			local token=Duel.CreateToken(tp,id+o*2)
			-- 将创建的衍生物以表侧表示进行分步特殊召唤（SpecialSummonStep）。
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 结束分步特殊召唤并统一触发相关召唤时点（SpecialSummonComplete）。
		Duel.SpecialSummonComplete()
	end
end
