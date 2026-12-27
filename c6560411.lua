--黒薔薇の破滅竜
-- 效果：
-- 植物族调整＋调整以外的怪兽1只以上
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：每次对方把怪兽的效果发动，给与对方600伤害，对方场上的全部怪兽的攻击力下降600。
-- ②：自己·对方的主要阶段，把这张卡解放才能发动。从额外卡组把1只「黑蔷薇龙」当作同调召唤作特殊召唤。
-- ③：把墓地的这张卡除外才能发动。从自己墓地把1只4星以下的植物族调整特殊召唤。
local s,id,o=GetID()
-- 初始化「黑蔷薇破灭龙」的卡名关联、苏生限制、同调召唤手续以及①②③四个效果
function s.initial_effect(c)
	-- 记录本卡卡文中记载了「黑蔷薇龙」(73580471)卡名
	aux.AddCodeList(c,73580471)
	c:EnableReviveLimit()
	-- 设置同调召唤手续：植物族调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_PLANT),aux.NonTuner(nil),1)
	-- ①（监听登记）：对方每次发动怪兽效果时记录标记（不入连锁且不可被无效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetOperation(s.regop)
	c:RegisterEffect(e1)
	-- ①：每次对方把怪兽的效果发动，给与对方600伤害，对方场上的全部怪兽的攻击力下降600。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.damcon)
	e2:SetOperation(s.damop)
	c:RegisterEffect(e2)
	-- ②：自己·对方的主要阶段，把这张卡解放才能发动。从额外卡组把1只「黑蔷薇龙」当作同调召唤作特殊召唤。（这个卡名的②效果1回合只能使用1次）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- ③：把墓地的这张卡除外才能发动。从自己墓地把1只4星以下的植物族调整特殊召唤。（这个卡名的③效果1回合只能使用1次）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o)
	-- 设置发动代价：将墓地中的本卡表侧除外
	e4:SetCost(aux.bfgcost)
	e4:SetTarget(s.sptg2)
	e4:SetOperation(s.spop2)
	c:RegisterEffect(e4)
end
-- 监听处理函数：当对方发动怪兽效果时，为本卡注册持续至连锁结束的临时标记
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if rp==1-tp and re:IsActiveType(TYPE_MONSTER) then
		e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_CHAIN,0,1)
	end
end
-- ①效果处理触发条件：确认刚处理完的连锁为对方发动的怪兽效果、对方LP大于0且本卡持有对应标记
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判定对方玩家发动且对方LP>0、本卡已记录标记、连锁效果为怪兽效果
	return ep~=tp and Duel.GetLP(1-tp)>0 and c:GetFlagEffect(id)~=0 and re:IsActiveType(TYPE_MONSTER)
end
-- ①效果处理函数：提示卡片动画，给予对方600点效果伤害，若成功造成伤害则使对方场上全部表侧表示怪兽攻击力下降600
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方展示本卡发动（不入连锁）的提示动画
	Duel.Hint(HINT_CARD,0,id)
	-- 给予对方600点效果伤害，并确认实际造成了伤害
	if Duel.Damage(1-tp,600,REASON_EFFECT)>0 then
		-- 获取对方场上所有表侧表示的怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		if g:GetCount()==0 then return end
		-- 遍历对方场上的每只表侧表示怪兽
		for tc in aux.Next(g) do
			-- 对方场上的全部怪兽的攻击力下降600。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(-600)
			tc:RegisterEffect(e1)
		end
	end
end
-- ②效果发动条件：检查当前是否处于自己或对方的主要阶段
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为主要阶段
	return Duel.IsMainPhase()
end
-- ②效果发动代价：检查本卡是否可被解放，并将本卡解放作为代价
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	-- 把这张卡解放作为发动代价
	Duel.Release(c,REASON_COST)
end
-- ②效果过滤函数：筛选额外卡组中卡号为「黑蔷薇龙」(73580471)、可当作同调召唤特殊召唤且存在可用额外怪兽出场格的怪兽
function s.spfilter(c,e,tp,sc)
	return c:IsCode(73580471) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查在将本卡离场后，是否有可用于从额外卡组特殊召唤目标怪兽的空格
		and Duel.GetLocationCountFromEx(tp,tp,sc,c)>0
end
-- ②效果发动校验函数：检查同调素材强制限制并确认额外卡组存在可当作同调召唤特殊召唤的「黑蔷薇龙」
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否存在必须作为同调素材的限制
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查额外卡组中是否存在满足条件的「黑蔷薇龙」
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 设置连锁操作信息：声明本效果将从己方额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理函数：复核强制素材限制，从额外卡组选择1只「黑蔷薇龙」当作同调召唤特殊召唤并完成正规召唤程序
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查是否存在强制同调素材限制，若有则中止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从额外卡组选择1只满足条件的「黑蔷薇龙」
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil):GetFirst()
	-- 当作同调召唤从额外卡组特殊召唤「黑蔷薇龙」；【真缺陷/YGO395】调用 Duel.SpecialSummon(..., SUMMON_TYPE_SYNCHRO, ...) 前缺少 tc:SetMaterial(nil)，若该「黑蔷薇龙」曾被正规同调召唤过并回额外卡组，其 GetMaterial() 将残留上次的旧同调素材信息
	if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
		tc:CompleteProcedure()
	end
end
-- ③效果过滤函数：筛选墓地中4星以下、植物族调整且可被此效果特殊召唤的怪兽
function s.spfilter2(c,e,tp)
	return c:IsLevelBelow(4) and c:IsType(TYPE_TUNER) and c:IsRace(RACE_PLANT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果发动校验函数：检查己方主要怪兽格是否有空位且墓地是否存在除自身外的符合条件植物族调整
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认己方主要怪兽区域存在空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认墓地存在除本卡自身外的满足条件的4星以下植物族调整
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_GRAVE,0,1,e:GetHandler(),e,tp) end
	-- 设置连锁操作信息：声明本效果将从己方墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果处理函数：确认怪兽格有空位后，从己方墓地选择1只受王家长眠之谷过滤后的符合条件植物族调整特殊召唤
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方主要怪兽区域已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从墓地选择1只满足条件（且不被王家长眠之谷无效）的4星以下植物族调整
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选的怪兽以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
