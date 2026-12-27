--パラレル・テレポート
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是念动力族怪兽不能特殊召唤。
-- ①：把自己场上1只持有等级的念动力族怪兽解放才能发动。从卡组·额外卡组把1只7星以下的念动力族怪兽特殊召唤。解放的怪兽和这个效果特殊召唤的怪兽的原本等级不同的场合，再让自己失去那个相差×1000基本分。
local s,id,o=GetID()
-- 初始化卡片效果：注册卡片发动效果（e1）并登记本回合特殊召唤自定义活动计数器（id 3 存在里侧判定细节瑕疵）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是念动力族怪兽不能特殊召唤。①：把自己场上1只持有等级的念动力族怪兽解放才能发动。从卡组·额外卡组把1只7星以下的念动力族怪兽特殊召唤。解放的怪兽和这个效果特殊召唤的怪兽的原本等级不同的场合，再让自己失去那个相差×1000基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 注册特殊召唤活动计数器（ACTIVITY_SPSUMMON），用于判定本回合是否特召过非念动力族怪兽。[诊断提示 YGO346 - 细节瑕疵] 过滤函数 s.counterfilter 未校验 c:IsFaceup()；按 OCG 裁定里侧特召的怪兽不具备公开种族信息，建议改为 c:IsFaceup() and c:IsRace(RACE_PSYCHO) 以防里侧特召绕过或误判誓约计数。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 活动计数器过滤函数：判断特殊召唤的怪兽 c 是否为念动力族（返回 false 则计入违规次数）。缺陷/瑕疵：未校验 c:IsFaceup()，里侧特殊召唤时可能无法正确按非念动力族计数。
function s.counterfilter(c)
	return c:IsRace(RACE_PSYCHO)
end
-- 解放代价（cost）过滤函数：筛选自己场上持有等级（1星以上）且为念动力族、并且将其解放后卡组或额外卡组仍存在可特殊召唤目标的怪兽。
function s.costfilter(c,e,tp)
	return c:IsRace(RACE_PSYCHO) and c:IsLevelAbove(1)
		-- 检查将候选怪兽 c 解放后，自己卡组或额外卡组中是否存在至少1只满足 s.spfilter 条件的7星以下念动力族怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- 特殊召唤目标过滤函数：筛选卡组·额外卡组中7星以下、念动力族且可被此效果特殊召唤，并确保相应位置有足够空位的怪兽。
function s.spfilter(c,e,tp,ec)
	return c:IsRace(RACE_PSYCHO) and c:IsLevelBelow(7) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 若怪兽位于卡组，则检查将解放对象 ec 离场后的可用主怪兽区空位数是否大于0。
		and (c:IsLocation(LOCATION_DECK) and Duel.GetMZoneCount(tp,ec)>0
		-- 或若怪兽位于额外卡组，则检查将解放对象 ec 离场后能从额外卡组特召该怪兽 c 的可用空位数是否大于0。
		or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,ec,c)>0)
end
-- 发动代价（cost）函数：发动前检查本回合特殊召唤誓约计数为0且场上存在符合条件的可解放念动力族怪兽。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合内 tp 是否尚未进行过违反誓约（非念动力族）的特殊召唤。
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
		-- 检查 tp 场上是否存在至少1只满足 s.costfilter 的可解放怪兽。
		and Duel.CheckReleaseGroup(tp,s.costfilter,1,nil,e,tp) end
	-- 让 tp 从自己场上选择1只满足 s.costfilter 的怪兽作为解放对象。
	local g=Duel.SelectReleaseGroup(tp,s.costfilter,1,1,nil,e,tp)
	e:SetLabel(g:GetFirst():GetOriginalLevel())
	-- 将所选怪兽以代价原因（REASON_COST）解放。
	Duel.Release(g,REASON_COST)
	-- 这张卡发动的回合，自己不是念动力族怪兽不能特殊召唤。……解放的怪兽和这个效果特殊召唤的怪兽的原本等级不同的场合，再让自己失去那个相差×1000基本分。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(s.splimit)
	-- 向 tp 注册本回合生效的誓约效果 e1（禁止特殊召唤念动力族以外的怪兽）。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制目标函数：禁止特殊召唤种族不是念动力族的怪兽（注：若需严禁里侧特召，OCG 中通常配合 sumpos 判定或 IsFaceup 理解，此处仅检查 c:IsRace(RACE_PSYCHO)）。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_PSYCHO)
end
-- 发动目标/操作信息函数：确认已支付代价（e:IsCostChecked()），并登记从卡组·额外卡组特殊召唤1只怪兽的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked() end
	-- 向当前连锁登记从自己卡组或额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 效果处理函数：让 tp 从卡组·额外卡组选择1只7星以下念动力族怪兽表侧特殊召唤，并在其原本等级与已解放怪兽原本等级（e:GetLabel()）不同时计算等级差值 lv。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向 tp 发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让 tp 从卡组或额外卡组选择1只满足 s.spfilter 的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若选出怪兽且以表侧表示成功特殊召唤到 tp 场上，则进入后续等级差判定。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
		and tc:GetOriginalLevel()~=e:GetLabel() then
		local lv=0
		if tc:GetOriginalLevel()>e:GetLabel() then lv=tc:GetOriginalLevel()-e:GetLabel()
		else lv=e:GetLabel()-tc:GetOriginalLevel() end
		-- 使 tp 的基本分减少相差等级×1000（直接用 Duel.SetLP 扣减，属于失去LP而非受到伤害）。
		Duel.SetLP(tp,Duel.GetLP(tp)-lv*1000)
	end
end
