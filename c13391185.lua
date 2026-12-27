--聖騎士ガラハド
-- 效果：
-- 这张卡只要在场上表侧表示存在，当作通常怪兽使用。只要这张卡有名字带有「圣剑」的装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。
-- ●选择自己墓地1只名字带有「圣骑士」的怪兽才能发动。选择的怪兽加入手卡，选自己场上1张名字带有「圣剑」的装备魔法卡破坏。「圣骑士 加拉哈德」的这个效果1回合只能使用1次。
function c13391185.initial_effect(c)
	-- 这张卡只要在场上表侧表示存在，当作通常怪兽使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_ADD_TYPE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c13391185.eqcon1)
	e1:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_REMOVE_TYPE)
	e2:SetValue(TYPE_EFFECT)
	c:RegisterEffect(e2)
	-- 只要这张卡有名字带有「圣剑」的装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。●选择自己墓地1只名字带有「圣骑士」的怪兽才能发动。选择的怪兽加入手卡，选自己场上1张名字带有「圣剑」的装备魔法卡破坏。「圣骑士 加拉哈德」的这个效果1回合只能使用1次。（缺陷提示：e3的SetCategory漏写了CATEGORY_DESTROY，详见第60行）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(13391185,0))  --"返回手牌"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,13391185)
	e3:SetCondition(c13391185.thcon)
	e3:SetTarget(c13391185.thtg)
	e3:SetOperation(c13391185.thop)
	c:RegisterEffect(e3)
end
-- 定义eqcon1条件函数：当这张卡没有装备任何卡，或者装备卡组中不存在「圣剑」（0x207a）卡时返回true
function c13391185.eqcon1(e)
	local eg=e:GetHandler():GetEquipGroup()
	return not eg or not eg:IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- 定义eqcon2条件函数：当这张卡装备的卡组中存在至少1张「圣剑」（0x207a）卡时返回true
function c13391185.eqcon2(e)
	local eg=e:GetHandler():GetEquipGroup()
	return eg and eg:IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- 定义thcon条件函数：调用eqcon2，仅在这张卡装备有「圣剑」卡时允许发动起动效果e3
function c13391185.thcon(e,tp,eg,ep,ev,re,r,rp)
	return c13391185.eqcon2(e)
end
-- 定义thfilter过滤器：筛选字段为「圣骑士」（0x107a）、类型为怪兽且能加入手卡的卡
function c13391185.thfilter(c)
	return c:IsSetCard(0x107a) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义thtg目标函数：校验并选择自己墓地1只「圣骑士」怪兽作为对象，并设置CATEGORY_TOHAND操作信息；注：此处也漏设了后续必然执行的CATEGORY_DESTROY操作信息
function c13391185.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c13391185.thfilter(chkc) end
	-- 发动检查：确认自己墓地存在至少1只符合thfilter条件的「圣骑士」怪兽可供取对象
	if chk==0 then return Duel.IsExistingTarget(c13391185.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向玩家tp发送选择提示“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp选择自己墓地1只符合thfilter条件的怪兽作为本次效果对象并存入g
	local g=Duel.SelectTarget(tp,c13391185.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置本次连锁的操作信息为将对象怪兽g加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义desfilter过滤器：筛选表侧表示、字段为「圣剑」（0x207a）且类型为装备卡（TYPE_EQUIP）的卡
function c13391185.desfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x207a) and c:IsType(TYPE_EQUIP)
end
-- 定义thop效果处理函数：将对象怪兽加入手卡，若成功且确实进入手卡，则从自己魔陷区选1张「圣剑」装备魔法卡破坏
function c13391185.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的唯一目标怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查tc是否仍与本效果关联，将其加入手卡并确认实际加入数量大于0且tc当前位于手卡
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		-- 向玩家tp发送选择提示“请选择要破坏的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家tp从自己魔陷区选择1张表侧表示的「圣剑」装备魔法卡存入dg（不取对象）
		local dg=Duel.SelectMatchingCard(tp,c13391185.desfilter,tp,LOCATION_SZONE,0,1,1,nil)
		-- 插入效果中断Duel.BreakEffect()，使加入手卡与破坏装备卡视为不同时处理
		Duel.BreakEffect()
		-- 破坏选中的「圣剑」装备魔法卡dg；【真实脚本缺陷 YGO402】本效果卡文明写必定包含“选自己场上1张名字带有「圣剑」的装备魔法卡破坏”，但e3:SetCategory仅声明了CATEGORY_TOHAND，漏掉了CATEGORY_DESTROY（thtg中也漏设了对应的SetOperationInfo），导致依赖CATEGORY_DESTROY判定破坏效果的卡片无法正确识别并响应
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
