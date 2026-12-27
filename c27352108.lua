--チョバムアーマー・ドラゴン
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：对方怪兽的直接攻击宣言时才能发动。这张卡从手卡攻击表示特殊召唤。这个回合，这个效果特殊召唤的这张卡不会被战斗破坏，这张卡的战斗发生的对自己的战斗伤害变成一半。
-- ②：这张卡作为连接素材送去墓地的场合，以这张卡以外的自己墓地1只暗属性怪兽为对象才能发动。那只怪兽加入手卡。对方可以选自身墓地1只怪兽加入手卡。
function c27352108.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时才能发动。这张卡从手卡攻击表示特殊召唤。这个回合，这个效果特殊召唤的这张卡不会被战斗破坏，这张卡的战斗发生的对自己的战斗伤害变成一半。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c27352108.spcon)
	e1:SetTarget(c27352108.sptg)
	e1:SetOperation(c27352108.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡作为连接素材送去墓地的场合，以这张卡以外的自己墓地1只暗属性怪兽为对象才能发动。那只怪兽加入手卡。对方可以选自身墓地1只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,27352108)
	e2:SetCondition(c27352108.thcon)
	e2:SetTarget(c27352108.thtg)
	e2:SetOperation(c27352108.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件判断函数，确认当前攻击者为对方怪兽且处于直接攻击状态。
function c27352108.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击怪兽的控制者不是自己（tp）且攻击对象为空（即直接攻击宣言）。
	return Duel.GetAttacker():GetControler()~=tp and Duel.GetAttackTarget()==nil
end
-- ①效果的对象/处理检查函数，确认自身怪兽区有空位且这张卡能以表侧攻击表示特殊召唤。
function c27352108.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个空位（chk==0发动前检测）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置连锁操作信息：将这张卡1张特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若这张卡仍与效果关联，则从手卡以表侧攻击表示特殊召唤，并为其赋予本回合不会被战斗破坏及战斗伤害减半的永续效果。
function c27352108.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 分步执行将这张卡以表侧攻击表示特殊召唤到自己场上的操作，成功则进入分支附加后续效果。
	if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
		-- 这个回合，这个效果特殊召唤的这张卡不会被战斗破坏
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 这张卡的战斗发生的对自己的战斗伤害变成一半。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CHANGE_INVOLVING_BATTLE_DAMAGE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		-- 设定该效果的数值函数：使自己（0）因这张卡战斗受到的战斗伤害变为一半（HALF_DAMAGE）。
		e2:SetValue(aux.ChangeBattleDamage(0,HALF_DAMAGE))
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程（必须与SpecialSummonStep配对调用）。
	Duel.SpecialSummonComplete()
end
-- ②效果的发动条件判断函数：这张卡当前在墓地且送去墓地的原因是作为连接素材（REASON_LINK）。
function c27352108.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_LINK
end
-- ②效果的自己墓地回收过滤函数：检查卡片是暗属性且可以加入手卡。
function c27352108.thfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToHand()
end
-- ②效果的取对象函数：校验或选择自己墓地这张卡以外的1只暗属性怪兽作为对象。
function c27352108.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c27352108.thfilter(chkc) and chkc~=e:GetHandler() end
	-- 发动前检测自己墓地是否存在除这张卡以外、满足thfilter条件的至少1只暗属性怪兽。
	if chk==0 then return Duel.IsExistingTarget(c27352108.thfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向自己（tp）发送选择卡片提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在自己墓地（排除自身）选择1只满足条件的暗属性怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c27352108.thfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：将选中的对象卡1张加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 对方墓地回收过滤函数：检查卡片是怪兽且可以加入手卡（注：此处IsAbleToHand()未传1-tp参数，若对方自身受到无法加入手卡的效果限制时会漏判）。
function c27352108.thfilter2(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的处理函数：把对象怪兽加入手卡后，询问对方是否选自身墓地1只怪兽加入手卡。【真实缺陷/裁定偏差】if tc:IsRelateToEffect(e)将对方的回收也包在内，而官方裁定（cid=14632）明确即使对象怪兽无法加入手卡，对方仍可选自身墓地怪兽加入手卡（视为同时处理）；此外第82行漏传reason_player参数1-tp。
function c27352108.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取连锁发动时选取的自己墓地暗属性怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽加入持有者（自己）的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 获取对方（1-tp）墓地中所有受王家长眠之谷过滤后可加入手卡的怪兽组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c27352108.thfilter2),1-tp,LOCATION_GRAVE,0,nil)
		-- 若对方墓地存在可选怪兽，则询问对方是否选1只加入手卡。
		if g:GetCount()>0 and Duel.SelectYesNo(1-tp,aux.Stringid(27352108,0)) then  --"是否选墓地怪兽加入手卡？"
			-- 向对方（1-tp）发送选择卡片提示：“请选择要加入手牌的卡”。
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:Select(1-tp,1,1,nil)
			-- 将对方选择的怪兽加入其手卡。【真实缺陷 YGO390】此处仅传3参Duel.SendtoHand(sg,nil,REASON_EFFECT)，漏传第4参数1-tp；ocgcore底层（libduel.cpp）默认将reason_player记为tp而非1-tp，实战中若涉及以“对方让卡加入手卡”为条件的判定会产生归属错误，且配套滤器thfilter2建议同步改用IsAbleToHand(1-tp)。
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
		end
	end
end
