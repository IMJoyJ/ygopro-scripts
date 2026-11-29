--華麗なる三面鏡
local s,id,o=GetID()
-- 初始化卡片效果：记述相关卡号「76812113」（鹰身女郎），并注册①发动效果与②墓地起动效果。
function s.initial_effect(c)
	-- 记录这张卡的效果文本中记述了卡号76812113（鹰身女郎）。
	aux.AddCodeList(c,76812113)
	-- ①：从卡组把1只「鹰身」怪兽加入手卡。自己场上没有怪兽存在，对方场上有怪兽存在的场合，可以再从自己的手卡·墓地把1只「鹰身女郎」或者有那个卡名记述的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。自己的手卡·场上的怪兽作为融合素材，把1只风属性或地属性的融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_FUSION_SUMMON+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价：把墓地的这张卡作为代价除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.fsptg)
	e2:SetOperation(s.fspop)
	c:RegisterEffect(e2)
end
-- 过滤条件：筛选可加入手卡的「鹰身」怪兽。
function s.filter(c)
	return c:IsSetCard(0x64) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的目标检查与信息设置：确认卡组存在可加入手卡的「鹰身」怪兽，并设置加入手卡的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断卡组是否存在至少1只满足条件的「鹰身」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 声明本次效果将从自己卡组把1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 过滤条件：筛选卡名是「76812113」（鹰身女郎）或文本记述了该卡名、且可特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	-- 判断卡是否为怪兽，且本身卡名为76812113或卡面文本记述了76812113。
	return c:IsType(TYPE_MONSTER) and aux.IsCodeOrListed(c,76812113)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的处理过程：从卡组检索1只「鹰身」怪兽加入手卡，若满足己方空场且对方有怪兽，可再从手卡·墓地特召1只相关怪兽。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从卡组选择1只满足条件的「鹰身」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开确认加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
		if g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND)
			-- 检查自己怪兽区是否没有怪兽（数量为0）。
			and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
			-- 检查对方怪兽区是否存在怪兽（数量大于0）。
			and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
			-- 检查自己怪兽区是否有可供特殊召唤的空位。
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查自己手卡或墓地是否存在不受「王家长眠之谷」影响且满足条件的特召对象怪兽。
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp)
			-- 询问玩家是否追加执行从手卡·墓地特殊召唤怪兽的可选效果。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 插入效果处理分隔，使后续特殊召唤与前面的检索视为不同时处理。
			Duel.BreakEffect()
			-- 向自己发送选择提示：请选择要特殊召唤的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让玩家从手卡或墓地选择1只不受「王家长眠之谷」影响且满足条件的怪兽。
			local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
			-- 将选中的怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 融合素材过滤条件：筛选不受当前效果影响的卡片。
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤条件：筛选可融合召唤的风属性或地属性融合怪兽，并检查是否存在可用的融合素材组合。
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsAttribute(ATTRIBUTE_WIND+ATTRIBUTE_EARTH) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ②效果的目标检查与信息设置：确认能使用手卡·场上（及连锁素材效果）的怪兽融合召唤风或地属性融合怪兽，并设置特召操作信息。
function s.fsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取玩家可用作融合素材的手卡·场上怪兽，并过滤掉不受此效果影响的卡。
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		-- 检查额外卡组是否存在可用当前常规融合素材进行融合召唤的目标怪兽。
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取当前对玩家生效的连锁融合素材效果。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若存在连锁融合素材效果，检查额外卡组是否存在可用该替代素材群进行融合召唤的怪兽。
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 声明本次效果将从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理过程：从额外卡组选择1只风属性或地属性融合怪兽，选择对应融合素材送去墓地后将其融合召唤。
function s.fspop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取玩家可用作融合素材的手卡·场上怪兽，并过滤掉不受此效果影响的卡。
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 从额外卡组获取所有可用常规融合素材进行融合召唤的融合怪兽组。
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取当前对玩家生效的连锁融合素材效果。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，获取额外卡组所有可用该替代素材进行融合召唤的融合怪兽组。
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		::cancel::
		-- 向自己发送选择提示：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断选中的融合怪兽是否使用常规融合素材路径处理（非连锁素材路径或玩家不选择使用连锁素材）。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce~=nil and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从常规素材群中为选中的融合怪兽选择所需的融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			if #mat1==0 then goto cancel end
			tc:SetMaterial(mat1)
			-- 将选中的融合素材作为融合召唤的素材因效果送去墓地。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 插入效果处理分隔，使融合召唤与素材送墓视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的融合怪兽以融合召唤方式表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce~=nil then
			-- 若走连锁素材路径，让玩家从连锁素材群中为选中的融合怪兽选择融合素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			if #mat2==0 then goto cancel end
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
