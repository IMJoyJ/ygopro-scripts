--影霊衣の万華鏡
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：等级合计直到变成和仪式召唤的怪兽相同为止，把自己的手卡·场上1只怪兽解放或者作为解放的代替而把额外卡组1只怪兽送去墓地，从手卡把「影灵衣」仪式怪兽任意数量仪式召唤。
-- ②：自己场上没有怪兽存在的场合，从自己墓地把1只「影灵衣」怪兽和这张卡除外才能发动。从卡组把1张「影灵衣」魔法卡加入手卡。
function c51124303.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：等级合计直到变成和仪式召唤的怪兽相同为止，把自己的手卡·场上1只怪兽解放或者作为解放的代替而把额外卡组1只怪兽送去墓地，从手卡把「影灵衣」仪式怪兽任意数量仪式召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,51124303)
	e1:SetTarget(c51124303.target)
	e1:SetOperation(c51124303.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上没有怪兽存在的场合，从自己墓地把1只「影灵衣」怪兽和这张卡除外才能发动。从卡组把1张「影灵衣」魔法卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c51124303.thcon)
	e2:SetCost(c51124303.thcost)
	e2:SetTarget(c51124303.thtg)
	e2:SetOperation(c51124303.thop)
	c:RegisterEffect(e2)
end
-- 过滤可被仪式召唤的「影灵衣」仪式怪兽：需满足卡片自身的仪式素材过滤与素材组检查、可被仪式召唤，且给定素材怪兽可作为其仪式素材
function c51124303.spfilter(c,e,tp,mc)
	local mg=Group.FromCards(mc)
	-- 检查「影灵衣」仪式怪兽类型及卡片自定义的素材限制回调；此处LUA104属误报，mat_filter与mat_group_check是挂在仪式怪兽表上的静态回调函数（非实例方法），必须用点号读取并直接调用，若改用冒号会导致参数错位
	return c:IsSetCard(0xb4) and bit.band(c:GetType(),0x81)==0x81 and (not c.mat_filter or c.mat_filter(mc,tp)) and (not c.mat_group_check or c.mat_group_check(mg,tp))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
		and mc:IsCanBeRitualMaterial(c)
end
-- 判定仪式怪兽的等级是否匹配素材怪兽提供的特殊仪式等级（如可用于代替整只仪式素材的卡的自定义等级值），排除与素材通常等级相同的情况
function c51124303.rfilter(c,mc)
	local mlv=mc:GetRitualLevel(c)
	if mlv==mc:GetLevel() then return false end
	local lv=c:GetLevel()
	return lv==bit.band(mlv,0xffff) or lv==bit.rshift(mlv,16)
end
-- 检查给定素材怪兽能否满足仪式召唤条件：先收集手卡中可由该素材召唤的「影灵衣」仪式怪兽并计算可用怪兽区格数（若该素材在场上则腾出1格，受【青眼精灵龙】影响则最多特招1只），再判定能否匹配特殊仪式等级或凑出等级合计相等的组合
function c51124303.filter(c,e,tp)
	-- 获取自己手卡中（排除当前素材卡自身）可用当前素材卡进行仪式召唤的「影灵衣」仪式怪兽组
	local sg=Duel.GetMatchingGroup(c51124303.spfilter,tp,LOCATION_HAND,0,c,e,tp,c)
	-- 获取自己怪兽区域当前的可用空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if c:IsLocation(LOCATION_MZONE) then ft=ft+1 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	return sg:IsExists(c51124303.rfilter,1,nil,c) or sg:CheckWithSumEqual(Card.GetLevel,c:GetLevel(),1,ft)
end
-- 过滤额外卡组中可作为解放代替送去墓地的怪兽：必须具有大于0的等级且能够送去墓地
function c51124303.mfilter(c)
	return c:GetLevel()>0 and c:IsAbleToGrave()
end
-- 过滤位于自己主要怪兽区域（序号小于5）的怪兽，用于在场上没有空位时确保解放后能腾出位置
function c51124303.mzfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:GetSequence()<5
end
-- ①效果的目标与发动合法性检查：校验可用空位并收集手卡·场上（及有空位时的额外卡组）可用仪式素材，确认存在可完成仪式召唤的素材组合后登记特殊召唤操作信息
function c51124303.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己怪兽区域当前的可用空位数量
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<0 then return false end
		-- 获取自己当前可用于仪式召唤的素材卡片组（包含手卡、场上可解放怪兽及墓地的仪式魔人等卡）
		local mg=Duel.GetRitualMaterial(tp)
		if ft>0 then
			-- 当自己怪兽区域有空位时，获取额外卡组中有等级且可送去墓地的怪兽组作为代替解放的候选素材
			local mg2=Duel.GetMatchingGroup(c51124303.mfilter,tp,LOCATION_EXTRA,0,nil)
			mg:Merge(mg2)
		else
			mg=mg:Filter(c51124303.mzfilter,nil,tp)
		end
		return mg:IsExists(c51124303.filter,1,nil,e,tp)
	end
	-- 设置操作信息：本次效果将从自己手卡特殊召唤至少1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 仪式多体召唤子集校验函数：检查所选仪式怪兽组的等级合计是否严格等于素材怪兽的等级
function c51124303.RitualCheck(g,lv)
	return g:GetSum(Card.GetLevel)==lv
end
-- 生成仪式多体召唤的剪枝回调：在选卡过程中限制已选仪式怪兽组的等级合计不超过目标等级
function c51124303.RitualCheckAdditional(lv)
	return	function(g)
				return g:GetSum(Card.GetLevel)<=lv
			end
end
-- ①效果处理：选择1只素材怪兽（支持取消重选），再根据是否适用特殊仪式等级分别选择1只或多只等级合计相等的「影灵衣」仪式怪兽，设置素材后解放或从额外卡组送去墓地，最后进行仪式召唤并完成正规召唤程序
function c51124303.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域当前的可用空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<0 then return end
	::cancel::
	-- 获取自己当前可用于仪式召唤的素材卡片组
	local mg=Duel.GetRitualMaterial(tp)
	if ft>0 then
		-- 当怪兽区域有空位时，获取额外卡组中等级大于0且可送去墓地的怪兽组并入候选素材
		local mg2=Duel.GetMatchingGroup(c51124303.mfilter,tp,LOCATION_EXTRA,0,nil)
		mg:Merge(mg2)
	else
		mg=mg:Filter(c51124303.mzfilter,nil,tp)
	end
	-- 向玩家发送提示消息：请选择要解放（或从额外卡组送去墓地）的仪式素材卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local mat=mg:FilterSelect(tp,c51124303.filter,1,1,nil,e,tp)
	local mc=mat:GetFirst()
	if not mc then return end
	-- 获取自己手卡中（排除所选素材自身）能用该素材进行仪式召唤的「影灵衣」仪式怪兽组
	local sg=Duel.GetMatchingGroup(c51124303.spfilter,tp,LOCATION_HAND,0,mc,e,tp,mc)
	if mc:IsLocation(LOCATION_MZONE) then ft=ft+1 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	local b1=sg:IsExists(c51124303.rfilter,1,nil,mc)
	local b2=sg:CheckWithSumEqual(Card.GetLevel,mc:GetLevel(),1,ft)
	-- 若存在匹配特殊仪式等级的怪兽，且无法进行普通等级合计召唤或玩家选择使用特殊等级效果，则进入单体仪式召唤分支
	if b1 and (not b2 or Duel.SelectYesNo(tp,aux.Stringid(51124303,0))) then  --"是否作为仪式召唤需要的等级数值的解放使用？"
		-- 向玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tc=sg:Filter(c51124303.rfilter,nil,mc):SelectUnselect(nil,tp,false,true,1,1)
		if not tc then goto cancel end
		tc:SetMaterial(mat)
		if not mc:IsLocation(LOCATION_EXTRA) then
			-- 将作为素材的手卡·场上怪兽按仪式素材解放（若是墓地仪式魔人等卡则改为除外）
			Duel.ReleaseRitualMaterial(mat)
		else
			-- 将作为解放代替的额外卡组怪兽以效果·素材·仪式原因送去墓地
			Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		end
		-- 中断当前效果处理，使素材离场与随后的仪式特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将选中的仪式怪兽以仪式召唤方式表侧表示特殊召唤到自己场上（无视苏生限制）
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	else
		local lv=mc:GetLevel()
		-- 向玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 临时设置全局辅助检查函数aux.GCheckAdditional，限制选卡过程中等级合计不超过素材等级
		aux.GCheckAdditional=c51124303.RitualCheckAdditional(lv)
		local tg=sg:SelectSubGroup(tp,c51124303.RitualCheck,true,1,ft,lv)
		-- 选卡结束后清除aux.GCheckAdditional，避免影响后续其他效果判定
		aux.GCheckAdditional=nil
		if not tg then goto cancel end
		local tc=tg:GetFirst()
		while tc do
			tc:SetMaterial(mat)
			tc=tg:GetNext()
		end
		if not mc:IsLocation(LOCATION_EXTRA) then
			-- 将作为素材的手卡·场上怪兽按仪式素材解放（若是墓地仪式魔人等卡则改为除外）
			Duel.ReleaseRitualMaterial(mat)
		else
			-- 将作为解放代替的额外卡组怪兽以效果·素材·仪式原因送去墓地
			Duel.SendtoGrave(mat,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		end
		-- 中断当前效果处理，使素材离场与随后的仪式特殊召唤视为不同时处理
		Duel.BreakEffect()
		tc=tg:GetFirst()
		while tc do
			-- 分步将当前遍历到的仪式怪兽以仪式召唤方式表侧表示特殊召唤到自己场上
			Duel.SpecialSummonStep(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
			tc:CompleteProcedure()
			tc=tg:GetNext()
		end
		-- 完成所有分步特殊召唤的统一结算并触发召唤相关时点
		Duel.SpecialSummonComplete()
	end
end
-- ②效果发动条件：检查自己怪兽区域是否没有怪兽存在
function c51124303.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己怪兽区域的卡片数量是否为0
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
-- 过滤墓地除外代价候选卡：必须是「影灵衣」怪兽且能作为代价除外
function c51124303.cfilter(c)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ②效果发动代价：检查自身与墓地另1只「影灵衣」怪兽均能作为代价除外，满足时选择并一并除外
function c51124303.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost()
		-- 检查自己墓地是否存在至少1只满足条件可作为代价除外的「影灵衣」怪兽
		and Duel.IsExistingMatchingCard(c51124303.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只符合条件的「影灵衣」怪兽
	local g=Duel.SelectMatchingCard(tp,c51124303.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	g:AddCard(e:GetHandler())
	-- 将选中的墓地「影灵衣」怪兽与这张卡自身作为代价表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 过滤检索目标卡：必须是卡组的「影灵衣」魔法卡且能够加入手卡
function c51124303.thfilter(c)
	return c:IsSetCard(0xb4) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- ②效果发动合法性检查：确认卡组存在可检索的「影灵衣」魔法卡，并登记加入手卡的操作信息
function c51124303.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张满足条件的「影灵衣」魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c51124303.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：本次效果将从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：让玩家从卡组选择1张「影灵衣」魔法卡加入手卡，并给对方确认
function c51124303.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张「影灵衣」魔法卡
	local g=Duel.SelectMatchingCard(tp,c51124303.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡片以效果原因加入持有者的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
