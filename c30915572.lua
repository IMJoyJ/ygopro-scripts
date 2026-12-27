--星見獣ガリス
-- 效果：
-- 把手卡的这张卡给对方观看发动。自己卡组最上面的卡送去墓地，那张卡是怪兽的场合，给与对方基本分那只怪兽的等级×200的数值的伤害并把这张卡特殊召唤。那张卡是怪兽以外的场合，这张卡破坏。
function c30915572.initial_effect(c)
	-- 把手卡的这张卡给对方观看发动。自己卡组最上面的卡送去墓地，那张卡是怪兽的场合，给与对方基本分那只怪兽的等级×200的数值的伤害并把这张卡特殊召唤。那张卡是怪兽以外的场合，这张卡破坏。【缺陷提示(YGO402)：e1:SetCategory遗漏CATEGORY_DESTROY，详见第35行】
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30915572,0))  --"卡组最上面的卡送去墓地"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(c30915572.spcost)
	e1:SetTarget(c30915572.sptarget)
	e1:SetOperation(c30915572.spoperation)
	c:RegisterEffect(e1)
end
-- 发动代价检查：确认手卡中的这张卡尚未处于公开状态（用于满足给对方观看发动的条件）
function c30915572.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 发动合法性检查与操作信息登记：检查能否把卡组最上面1张卡送去墓地，以及自己怪兽区是否有空位且这张卡能否特殊召唤
function c30915572.sptarget(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己能否把卡组最上端的1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 检查自己主要怪兽区是否有空位，且这张卡能否被此效果特殊召唤
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的操作信息：预计将自己卡组最上端的1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
end
-- 效果处理：把卡组最上面的卡送去墓地，若为怪兽则造成等级×200的伤害并特殊召唤自身；若不是怪兽则破坏自身。【缺陷提示(YGO402)：e1:SetCategory未包含CATEGORY_DESTROY】
function c30915572.spoperation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 以效果原因把自己卡组最上端的1张卡送去墓地
	Duel.DiscardDeck(tp,1,REASON_EFFECT)
	-- 获取上一步操作实际送去墓地的卡片组
	local g=Duel.GetOperatedGroup()
	local tc=g:GetFirst()
	if tc then
		-- 中断效果处理，使后续的伤害/特殊召唤或破坏视为与送墓不同时处理
		Duel.BreakEffect()
		if tc:IsType(TYPE_MONSTER) then
			-- 给与对方基本分那只送去墓地的怪兽等级×200的数值的效果伤害
			Duel.Damage(1-tp,tc:GetLevel()*200,REASON_EFFECT)
			if not c:IsRelateToEffect(e) then return end
			-- 把与效果仍有联系的这张卡以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		else
			-- 【真实脚本缺陷/YGO402】若送去墓地的卡不是怪兽且这张卡仍与效果有联系，则破坏这张卡。但效果e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE+CATEGORY_DECKDES，遗漏了CATEGORY_DESTROY；依赖分类判定破坏效果的卡片或AI/检查器可能漏判。应在SetCategory中补上+CATEGORY_DESTROY。
			if c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
		end
	end
end
