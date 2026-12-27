--幻奏協奏曲
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己的手卡·场上的怪兽作为融合素材，把1只天使族融合怪兽融合召唤。那个时候，自己的灵摆区域存在的融合素材怪兽也能作为融合素材使用。
-- ②：这张卡在墓地存在的状态，「幻奏」融合怪兽被送去自己墓地的场合才能发动（伤害步骤也能发动）。这张卡回到卡组最下面。那之后，自己抽1张。
function c31458630.initial_effect(c)
	-- ①：自己的手卡·场上的怪兽作为融合素材，把1只天使族融合怪兽融合召唤。那个时候，自己的灵摆区域存在的融合素材怪兽也能作为融合素材使用。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,31458630)
	e1:SetTarget(c31458630.target)
	e1:SetOperation(c31458630.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，「幻奏」融合怪兽被送去自己墓地的场合才能发动（伤害步骤也能发动）。这张卡回到卡组最下面。那之后，自己抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31458630,1))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,31458631)
	e2:SetCondition(c31458630.drcon)
	e2:SetTarget(c31458630.drtg)
	e2:SetOperation(c31458630.drop)
	c:RegisterEffect(e2)
end
c31458630.fusion_effect=true
-- 灵摆区额外融合素材过滤器：能成为融合素材且不受本效果影响
function c31458630.filter0(c,e)
	return c:IsCanBeFusionMaterial() and not c:IsImmuneToEffect(e)
end
-- 常规融合素材过滤器：不受本效果影响
function c31458630.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤器：天使族融合怪兽、满足额外限制f、能被融合召唤且能用素材组m组成合法融合素材
function c31458630.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FAIRY) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果的发动检查与操作信息设置：检查手卡·场上·自己灵摆区能否融合召唤1只天使族融合怪兽（并兼容连锁素材EFFECT_CHAIN_MATERIAL），声明从额外卡组特召的信息
function c31458630.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己可用于融合召唤的手卡和场上怪兽素材组
		local mg1=Duel.GetFusionMaterial(tp)
		-- 将自己灵摆区满足条件的融合素材怪兽合并进素材组mg1
		mg1:Merge(Duel.GetMatchingGroup(c31458630.filter0,tp,LOCATION_PZONE,0,nil,e))
		-- 检查额外卡组是否存在可用mg1融合召唤的天使族融合怪兽
		local res=Duel.IsExistingMatchingCard(c31458630.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取玩家tp受到的连锁素材(EFFECT_CHAIN_MATERIAL)效果
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若受连锁素材影响，检查能否使用连锁素材提供的mg2完成融合召唤
				res=Duel.IsExistingMatchingCard(c31458630.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置当前连锁的特殊召唤操作信息（范围额外卡组，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：重新收集可用融合素材与可融合怪兽，让玩家选择并执行融合召唤（含连锁素材分支），最后完成融合召唤手续
function c31458630.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取手卡和场上当前不受本效果影响的融合素材怪兽组
	local mg1=Duel.GetFusionMaterial(tp):Filter(c31458630.filter1,nil,e)
	-- 将自己灵摆区当前符合条件且不受本效果影响的怪兽合并进mg1
	mg1:Merge(Duel.GetMatchingGroup(c31458630.filter0,tp,LOCATION_PZONE,0,nil,e))
	-- 筛选额外卡组中当前可用mg1融合召唤的天使族融合怪兽
	local sg1=Duel.GetMatchingGroup(c31458630.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取玩家tp当前受到的连锁素材效果
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，筛选可使用mg2融合召唤的天使族融合怪兽
		sg2=Duel.GetMatchingGroup(c31458630.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 提示玩家选择要特殊召唤（融合召唤）的融合怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断本次是否走常规融合分支（选中的tc属于sg1，且未选择使用连锁素材）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从mg1中选择tc的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将所选融合素材以融合素材且效果送墓的原因送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断效果处理，使素材送墓与融合怪兽特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 以融合召唤方式将tc从额外卡组表侧特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 连锁素材分支：让玩家从mg2中选择tc的融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ②效果的触发卡过滤器：控制者为tp的「幻奏」(0x9b)融合怪兽
function c31458630.cfilter(c,tp)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x9b) and c:IsControler(tp)
end
-- ②效果的发动条件：同时送去墓地的卡中不包含这张卡自身，且至少包含1只送去自己墓地的「幻奏」融合怪兽
function c31458630.drcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(c31458630.cfilter,1,nil,tp)
end
-- ②效果的发动检查与操作信息设置：检查自己能否抽1张且这张卡能否回到卡组，并声明回卡组与抽卡操作信息
function c31458630.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 发动合法性检查：自己可以抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		and c:IsAbleToDeck() end
	-- 设置当前连锁的回卡组操作信息（对象为这张卡自身c，数量1）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)
	-- 设置当前连锁的抽卡操作信息（玩家tp，数量1）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：若这张卡仍与效果保持联系则将其回到卡组最下面，实际进入卡组后再中断效果并抽1张
function c31458630.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- [真实脚本缺陷 / YGO402] 将这张卡回到卡组最下面，且drtg第102行已调用Duel.SetOperationInfo(0,CATEGORY_TODECK,c,1,0,0)，但e2:SetCategory仅设置了CATEGORY_DRAW，漏掉了CATEGORY_TODECK。漏标会导致依赖IsHasCategory(CATEGORY_TODECK)的判定识别不到本效果包含回卡组处理；正确写法应改为e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)。
	if c:IsRelateToEffect(e) and Duel.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0
		and c:IsLocation(LOCATION_DECK) then
		-- 中断效果处理，使自身回卡组与之后的抽卡视为不同时处理
		Duel.BreakEffect()
		-- 让玩家tp以效果原因抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
