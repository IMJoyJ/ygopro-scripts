--チェツカー
-- 效果：
-- 自己场上有怪兽存在的场合，这张卡不能召唤。
-- 可以把这张卡解放；从卡组把攻击力和守备力的数值相同的1只机械族怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段回到手卡。
-- 可以从自己墓地把这张卡除外，丢弃1张手卡；在自己场上把1只「碎铁片衍生物」（机械族·地·1星·攻0/守0）特殊召唤，这衍生物不能作为融合·同调·连接召唤的素材。
-- 「检固机工」的每个效果1回合各能使用1次。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤限制e0（场上有怪兽时不能召唤）、起动效果e1（解放自身特召攻守相同的机械族）以及墓地起动效果e2（除外自身并弃手卡特召衍生物）
function s.initial_effect(c)
	-- 自己场上有怪兽存在的场合，这张卡不能召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_CANNOT_SUMMON)
	e0:SetCondition(s.sumcon)
	c:RegisterEffect(e0)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把这张卡解放才能发动。攻击力和守备力的数值相同的1只机械族怪兽从卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，丢弃1张手卡才能发动。在自己场上把1只「铁废料衍生物」（机械族·地·1星·攻/守0）特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))  --"特殊召唤衍生物"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.tkcost)
	e2:SetTarget(s.tktg)
	e2:SetOperation(s.tkop)
	c:RegisterEffect(e2)
end
-- 召唤限制效果e0的条件函数：当自己怪兽区存在任意怪兽时限制成立
function s.sumcon(e)
	-- 检查自己怪兽区（LOCATION_MZONE）是否存在至少1张任意卡（aux.TRUE）
	return Duel.IsExistingMatchingCard(aux.TRUE,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 效果①的发动代价：把效果处理卡（自身）作为cost解放
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReleasable() end
	-- 将这张卡以REASON_COST原因解放
	Duel.Release(c,REASON_COST)
end
-- 效果①的特召筛选函数：筛选攻击力与守备力数值相同且可被特殊召唤的机械族怪兽
function s.spfilter(c,e,tp)
	-- 判定卡片为机械族且攻击力等于守备力（连接怪兽或非怪兽返回false）
	return c:IsRace(RACE_MACHINE) and aux.AtkEqualsDef(c)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的发动对象与合法性检测：检查自身解放后自己怪兽区是否有空位且卡组存在符合条件的对象，并登记卡组特召操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		-- 检查把这张卡从场上移开（解放）后自己怪兽区仍有至少1个可用空格
		return Duel.GetMZoneCount(tp,c)>0
			-- 检查自己卡组中是否存在至少1只满足s.spfilter条件的可特召怪兽
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 登记效果信息：涉及从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理函数：从卡组选1只攻守相同的机械族怪兽以表侧表示特召，并为其附加结束阶段回到手卡的延迟处理效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时自己怪兽区已无可用空位则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足s.spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 使用SpecialSummonStep分步特殊召唤该怪兽到自己场上（表侧表示）
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽在结束阶段回到手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetOperation(s.thop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCountLimit(1)
		tc:RegisterEffect(e1)
	end
	-- 结束特殊召唤分步流程，触发召唤成功相关时点
	Duel.SpecialSummonComplete()
end
-- 结束阶段延迟处理操作：提示发动卡号并将该怪兽返回持有者手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 显示本卡（77435268）的发动提示动画
	Duel.Hint(HINT_CARD,0,id)
	-- 以效果原因将该怪兽返回持有者手卡
	Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
end
-- 效果②的发动代价函数：检查能否除外墓地自身并丢弃1张手卡
function s.tkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查阶段委托aux.bfgcost确认墓地中的自身能否作为cost除外
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
		-- 同时检查自己手卡中是否存在至少1张可丢弃的卡
		and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 执行aux.bfgcost将墓地中的这张卡以cost表侧除外
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 让玩家选择1张手卡以cost丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 效果②的发动检测函数：检查自己怪兽区有空位且可特殊召唤「铁废料衍生物」
function s.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己能否特殊召唤「铁废料衍生物」（机械族·地·1星·攻/守0）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_MACHINE,ATTRIBUTE_EARTH) end
	-- 登记效果信息：包含生成1只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记效果信息：包含特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 效果②的处理函数：再次校验怪兽区空位和特召衍生物资格，若不满足则终止处理
function s.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
		-- 若当前无法特殊召唤该衍生物则中止处理
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_MACHINE,ATTRIBUTE_EARTH) then return end
	-- 在引擎中创建1只卡号为id+o的「铁废料衍生物」实例
	local token=Duel.CreateToken(tp,id+o)
	-- 将创建的衍生物以表侧表示特殊召唤到自己场上，成功后再附加素材限制
	if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这衍生物不能作为融合·同调·连接召唤的素材。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
		-- [YGO302冗余范围设置] e1为EFFECT_TYPE_SINGLE但未设置EFFECT_FLAG_SINGLE_RANGE，ocgcore effect::is_available()仅在存在EFFECT_FLAG_SINGLE_RANGE时才检查in_range，因此SetRange(LOCATION_MZONE)实际不生效；但因e1带EFFECT_FLAG_SET_AVAILABLE和RESET_EVENT+RESETS_STANDARD且衍生物离场即消灭，不影响场上禁素材效果的实际执行，可删除该冗余SetRange
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(1)
		token:RegisterEffect(e1)
		-- [YGO332冗余范围继承] 克隆e1得到的e2（禁止作为融合素材）同样继承了无EFFECT_FLAG_SINGLE_RANGE的SetRange(LOCATION_MZONE)，范围限制本身不生效；因衍生物仅在场存在且带RESETS_STANDARD与EFFECT_FLAG_SET_AVAILABLE，无实质玩法缺陷
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
		e2:SetValue(s.fuslimit)
		token:RegisterEffect(e2)
		-- [YGO332冗余范围继承] 克隆e1得到的e3（禁止作为同调素材）同样继承了无EFFECT_FLAG_SINGLE_RANGE的SetRange(LOCATION_MZONE)，范围限制本身不生效；因衍生物仅在场存在且带RESETS_STANDARD与EFFECT_FLAG_SET_AVAILABLE，无实质玩法缺陷
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
		token:RegisterEffect(e3)
	end
end
-- 融合素材限制的Value函数：仅当召唤类型为融合召唤（SUMMON_TYPE_FUSION）时禁止作为素材
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
