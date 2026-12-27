--灰滅の憤怒
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只炎族·暗属性怪兽送去墓地。那之后，可以从自己墓地把1只5星以上的炎族怪兽加入手卡。这张卡的发动后，直到回合结束时自己不是炎族怪兽不能从额外卡组特殊召唤。
-- ②：把墓地的这张卡除外才能发动。自己的手卡·场上的怪兽作为融合素材，把1只炎族融合怪兽融合召唤。
local s,id,o=GetID()
-- 注册卡片的两个效果：e1为通常魔法发动时的送墓并可选回收效果，e2为墓地除外融合召唤炎族融合怪兽的起动效果（注：e2设置了多余的EVENT_FREE_CHAIN但对EFFECT_TYPE_IGNITION无实际影响）
function s.initial_effect(c)
	-- ①：从卡组把1只炎族·暗属性怪兽送去墓地。那之后，可以从自己墓地把1只5星以上的炎族怪兽加入手卡。（卡文共通前提：这个卡名的①②的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tgtg)
	e1:SetOperation(s.tgop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。自己的手卡·场上的怪兽作为融合素材，把1只炎族融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"融合召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为将墓地的这张卡作为Cost除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.fstg)
	e2:SetOperation(s.fsop)
	c:RegisterEffect(e2)
end
s.fusion_effect=true
-- 定义①效果卡组送墓的过滤函数，要求为炎族·暗属性且可被送去墓地的怪兽
function s.tgfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_PYRO) and c:IsAbleToGrave()
end
-- ①效果的目标判定函数：检查发动条件并声明卡组送墓的操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1只可送去墓地的炎族·暗属性怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 声明当前连锁将从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果墓地回收的过滤函数，要求为5星以上的炎族怪兽且可加入手卡
function s.thfilter(c,tc)
	return c:IsRace(RACE_PYRO) and c:IsType(TYPE_MONSTER)
		and c:IsAbleToHand() and c:IsLevelAbove(5)
end
-- ①效果的处理函数：先从卡组将1只暗属性·炎族怪兽送墓，成功后可再选自己墓地1只5星以上炎族怪兽加入手卡
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择提示信息：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方从卡组选择1只满足tgfilter条件的暗属性·炎族怪兽并取得该卡
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	-- 将选中的怪兽作为效果送去墓地，确认操作成功且该卡确实位于墓地
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE)
		-- 检查自己墓地是否存在满足thfilter且不受王家长眠之谷影响的怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil,tc)
		-- 询问己方是否要发动可选的后续处理：“是否把炎族怪兽加入手卡？”
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把炎族怪兽加入手卡？"
		-- 向己方玩家发送选择提示信息：“请选择要加入手牌的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让己方从自己墓地选择1只满足thfilter且不受王家长眠之谷影响的怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil,tc)
		-- 插入BreakEffect，使卡组送墓与墓地回收视为不同时处理
		Duel.BreakEffect()
		-- [真实缺陷/YGO402] 将选中的怪兽加入持有者手卡；但效果 e1 的 SetCategory 仅写了 CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION，漏写了 CATEGORY_TOHAND。正确思路是在 e1:SetCategory 中补充 CATEGORY_TOHAND（仅影响分类判定，不会因 SetOperationInfo 未声明卡组回手而误触发灰流丽）。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
	-- 这张卡的发动后，直到回合结束时自己不是炎族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- [真实缺陷/规范缺失/YGO393] 为自己玩家注册直到回合结束时的炎族额外卡组特召自肃；但注册前缺少 `if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end` 守卫。常规直接发动本卡时行为符合官方裁定（无论送墓/回收是否成功，只要效果未被无效都施加自肃）；但若本卡①的效果处理被其他卡复制发动，可能会错误地施加「这张卡的发动后」的自肃。正确思路是在注册自肃前加上该守卫。
	Duel.RegisterEffect(e1,tp)
end
-- 定义自肃过滤条件：禁止从额外卡组特殊召唤炎族以外的怪兽
function s.splimit(e,c)
	return not c:IsRace(RACE_PYRO) and c:IsLocation(LOCATION_EXTRA)
end
-- 定义融合素材过滤函数，排除不受本效果影响的怪兽
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 定义融合怪兽过滤函数，要求为可被融合召唤、满足给定素材集合m且种族为炎族的融合怪兽
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
		and (not f or f(c)) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ②效果的目标判定函数：检查自己是否能融合召唤炎族融合怪兽并声明特召操作信息
function s.fstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己可用的手卡·场上融合素材（含受额外融合素材效果影响的卡）
		local mg1=Duel.GetFusionMaterial(tp)
		-- 检查额外卡组是否存在可用mg1作为素材融合召唤的炎族融合怪兽
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 检查自己是否受到连锁素材类融合效果（ce）的影响
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在存在连锁素材效果ce时，改用ce提供的素材组mg2与限制mf检查是否存在可融合召唤的炎族融合怪兽
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 声明当前连锁将从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理函数：按常规融合素材或连锁素材效果完成1只炎族融合怪兽的融合召唤
function s.fsop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己可用的手卡·场上融合素材，并过滤掉不受本效果影响的怪兽
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 筛选出额外卡组中可用常规素材mg1融合召唤的炎族融合怪兽集合sg1
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 检查自己是否受到连锁素材类融合效果（ce）的影响
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果ce，筛选出可用mg2和mf融合召唤的炎族融合怪兽集合sg2
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽是否采用常规融合素材（不在sg2中或玩家选择不使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让己方从常规素材mg1中选择目标融合怪兽tc所需的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将所选融合素材作为效果·融合素材送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 插入BreakEffect，使融合素材送墓与融合怪兽特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 将融合怪兽tc以融合召唤方式表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 在采用连锁素材效果分支时，让己方从mg2中选择目标融合怪兽tc所需的融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
