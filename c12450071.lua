--プロキシー・F・マジシャン
-- 效果：
-- 效果怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。自己场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
-- ②：这张卡所连接区有融合怪兽融合召唤的场合才能发动。从手卡把1只攻击力1000以下的怪兽特殊召唤。
function c12450071.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义连接召唤手续：使用2只以上效果怪兽作为连接素材（结合自身连接标记数2，即为「效果怪兽2只」）
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2)
	-- ①：自己主要阶段才能发动。自己场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12450071,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,12450071)
	e1:SetTarget(c12450071.target)
	e1:SetOperation(c12450071.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡所连接区有融合怪兽融合召唤的场合才能发动。从手卡把1只攻击力1000以下的怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12450071,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,12450072)
	e2:SetCondition(c12450071.spcon)
	e2:SetTarget(c12450071.sptg)
	e2:SetOperation(c12450071.spop)
	c:RegisterEffect(e2)
end
-- 融合素材过滤函数：排除不受当前效果影响的怪兽
function c12450071.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：检查是否为符合额外条件f、能以此效果进行融合召唤，且当前素材组m满足其融合素材条件的融合怪兽
function c12450071.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果的发动检查与目标设置：确认当前己方场上（或受连锁素材影响时可用范围内）存在可融合召唤的融合怪兽，并设置特殊召唤操作信息
function c12450071.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取己方可用的融合素材并仅筛选位于自己场上的怪兽
		local mg1=Duel.GetFusionMaterial(tp):Filter(Card.IsOnField,nil)
		-- 检查额外卡组中是否存在可以用当前场上素材融合召唤的融合怪兽
		local res=Duel.IsExistingMatchingCard(c12450071.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取当前作用于己方的连锁素材（Chain Material）效果
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若常规场上素材无法融合，则使用连锁素材效果提供的素材组重新检查额外卡组是否能融合召唤
				res=Duel.IsExistingMatchingCard(c12450071.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置操作信息：预计从己方额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：使用自己场上的怪兽（或配合连锁素材效果）作为融合素材，从额外卡组把1只融合怪兽融合召唤
function c12450071.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 重新获取己方场上且不受此效果影响的融合素材怪兽组
	local mg1=Duel.GetFusionMaterial(tp):Filter(Card.IsOnField,nil):Filter(c12450071.filter1,nil,e)
	-- 获取额外卡组中可以用当前场上素材融合召唤的所有融合怪兽
	local sg1=Duel.GetMatchingGroup(c12450071.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取当前作用于己方的连锁素材效果
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，则获取额外卡组中可以用连锁素材进行融合召唤的所有融合怪兽
		sg2=Duel.GetMatchingGroup(c12450071.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向己方玩家发送选择提示：“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 若所选融合怪兽可用常规场上素材召唤，且不可用连锁素材召唤或玩家选择不使用连锁素材效果，则走常规融合流程
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让己方从场上可用素材中选择该融合怪兽所需的一组融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将所选融合素材以融合素材效果送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使素材送墓与后续融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 将所选怪兽以融合召唤方式表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 若使用连锁素材效果，则从连锁素材提供的素材组中选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- 触发条件过滤函数：检查怪兽是否为表侧表示、以融合召唤方式特殊召唤的融合怪兽，且包含在当前连接区卡片组g内
function c12450071.cfilter(c,g)
	return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsSummonType(SUMMON_TYPE_FUSION) and g:IsContains(c)
end
-- 特殊召唤过滤函数：检查手卡怪兽是否攻击力在1000以下且能以常规效果特殊召唤
function c12450071.spfilter(c,e,tp)
	return c:IsAttackBelow(1000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动条件：检查这张卡的连接区是否有融合怪兽被融合召唤成功，且被特召组不包含自身
function c12450071.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO396】此处仅通过 GetLinkedGroup() 检查当前仍在连接区的怪兽组，配合 cfilter 中的 IsFaceup()，若融合怪兽在融合召唤成功后的诱发窗口前就立即离场或变为里侧（如自爆类场景），GetLinkedGroup() 将不再包含该怪兽导致漏触发；正确做法应配合 GetLinkedZone() 与 c:GetPreviousSequence()/c:GetPreviousControler() 判断召唤时所在位置
	local lg=e:GetHandler():GetLinkedGroup()
	return lg and eg:IsExists(c12450071.cfilter,1,nil,lg) and not eg:IsContains(e:GetHandler())
end
-- ②效果的发动检查与目标设置：确认己方主要怪兽区有空位且手卡存在可特召的攻击力1000以下怪兽，并登记操作信息
function c12450071.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方主要怪兽区是否至少有1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡是否存在满足条件的攻击力1000以下怪兽
		and Duel.IsExistingMatchingCard(c12450071.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从己方手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的处理函数：确认有空位后，从手卡选择1只攻击力1000以下的怪兽表侧表示特殊召唤
function c12450071.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时己方主要怪兽区已无空位，则不进行特殊召唤直接结束
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从手卡选择1只攻击力1000以下且可特殊召唤的怪兽
	local g=Duel.SelectMatchingCard(tp,c12450071.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
