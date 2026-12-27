--超重武者タマ－C
-- 效果：
-- 「超重武者 魂-C」的效果1回合只能使用1次。
-- ①：自己场上没有「超重武者」怪兽以外的怪兽存在，自己墓地没有魔法·陷阱卡存在的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽和这张卡从场上送去墓地。那之后，把持有和送去墓地的那2只怪兽的原本等级合计相同等级的1只「超重武者」同调怪兽从额外卡组当作同调召唤作特殊召唤。
function c9402966.initial_effect(c)
	-- 「超重武者 魂-C」的效果1回合只能使用1次。①：自己场上没有「超重武者」怪兽以外的怪兽存在，自己墓地没有魔法·陷阱卡存在的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽和这张卡从场上送去墓地。那之后，把持有和送去墓地的那2只怪兽的原本等级合计相同等级的1只「超重武者」同调怪兽从额外卡组当作同调召唤作特殊召唤。（注：e1 的 SetCategory 漏写 CATEGORY_TOGRAVE，详见第50行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,9402966)
	e1:SetCondition(c9402966.sccon)
	e1:SetTarget(c9402966.sctg)
	e1:SetOperation(c9402966.scop)
	c:RegisterEffect(e1)
end
-- 定义非「超重武者」怪兽的过滤函数：里侧表示怪兽或卡名不含「超重武者」（0x9a）的怪兽。
function c9402966.cfilter(c)
	return c:IsFacedown() or not c:IsSetCard(0x9a)
end
-- ①效果的发动条件：自己场上没有「超重武者」以外（含里侧）的怪兽，且自己墓地没有魔法·陷阱卡。
function c9402966.sccon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区不存在里侧表示或非「超重武者」的怪兽。
	return not Duel.IsExistingMatchingCard(c9402966.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己墓地不存在任何魔法卡或陷阱卡。
		and not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_SPELL+TYPE_TRAP)
end
-- 定义对方怪兽对象过滤函数：必须是表侧表示且等级大于0，并且额外卡组存在对应原本等级合计的「超重武者」同调怪兽可供特召。
function c9402966.filter(c,e,tp,lv,mc)
	return c:IsFaceup() and c:GetLevel()>0
		-- 检查额外卡组是否存在等级等于双方原本等级合计、且在2只怪兽离场后有足够空格可当作同调召唤特召的「超重武者」同调怪兽。
		and Duel.IsExistingMatchingCard(c9402966.scfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,lv+c:GetOriginalLevel(),Group.FromCards(c,mc))
end
-- 定义额外卡组同调怪兽过滤函数：必须是「超重武者」同调怪兽、等级匹配、可当作同调召唤正规特召，且额外怪兽区/连接端有空位。
function c9402966.scfilter(c,e,tp,lv,mg)
	return c:IsSetCard(0x9a) and c:IsLevel(lv) and c:IsType(TYPE_SYNCHRO)
		-- 检查该同调怪兽能否被本效果当作同调召唤特殊召唤，以及把 mg 送墓腾出位置后从额外卡组特召的格子是否足够。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mg,c)>0
end
-- ①效果的目标处理函数：计算本卡原本等级，检测对方场上是否存在合法对象并检查必须作为同调素材的限制。
function c9402966.sctg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local c=e:GetHandler()
	local lv=c:GetOriginalLevel()
	-- 发动条件检测：确认对方怪兽区存在至少1只符合条件的表侧表示怪兽作为对象。
	if chk==0 then return Duel.IsExistingTarget(c9402966.filter,tp,0,LOCATION_MZONE,1,nil,e,tp,lv,c)
		-- 检查当前是否受「必须作为同调素材」类效果（如波动龙 声子龙）限制导致无法执行非正规素材的同调召唤。
		and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) end
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从对方怪兽区选择1只符合条件的表侧表示怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c9402966.filter,tp,0,LOCATION_MZONE,1,1,nil,e,tp,lv,c)
	g:AddCard(c)
	-- 设置连锁操作信息：登记将对象怪兽与本卡共2张送去墓地的操作（CATEGORY_TOGRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,2,0,0)
	-- 设置连锁操作信息：登记从额外卡组特殊召唤1只怪兽的操作（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：校验素材限制与对象关联后，将2只怪兽送去墓地，再从额外卡组选等级合计相同的「超重武者」同调怪兽当作同调召唤作特殊召唤。
function c9402966.scop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 效果处理时再次检查是否受「必须作为同调素材」效果限制，若受限则中断处理。
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local g=Group.FromCards(c,tc)
	-- 【脚本缺陷 / YGO402】真实缺陷：本行调用 Duel.SendtoGrave 将2只怪兽送去墓地（且卡文明确要求送墓、sctg第41行也设置了 CATEGORY_TOGRAVE 操作信息），但 e1 第7行 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TOGRAVE。影响：依赖 e:IsHasCategory(CATEGORY_TOGRAVE) 判定的效果无法正确识别本效果包含送墓处理。正确写法应为 e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)。
	if Duel.SendtoGrave(g,REASON_EFFECT)==2 and c:GetLevel()>0 and c:IsLocation(LOCATION_GRAVE)
		and tc:GetLevel()>0 and tc:IsLocation(LOCATION_GRAVE) then
		local lv=c:GetLevel()+tc:GetLevel()
		-- 提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从额外卡组选择1只等级等于送墓2只怪兽等级合计的「超重武者」同调怪兽。
		local sg=Duel.SelectMatchingCard(tp,c9402966.scfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,lv,nil)
		local tc=sg:GetFirst()
		if tc then
			-- 插入效果中断，使前面的送墓与后面的特殊召唤视为「那之后」的不同时处理（会导致前序事件错时点）。
			Duel.BreakEffect()
			tc:SetMaterial(nil)
			-- 将选中的「超重武者」同调怪兽当作同调召唤以表侧表示特殊召唤，成功后调用 CompleteProcedure 标记完成正规召唤手续。
			if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
				tc:CompleteProcedure()
			end
		end
	end
end
