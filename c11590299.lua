--ドラ・ドラ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡召唤的场合才能发动。从卡组把1只4星以下的龙族·炎属性怪兽加入手卡。
-- ②：1回合1次，自己主要阶段才能发动。自己卡组最上面的卡翻开。翻开的卡是龙族·炎属性怪兽的场合，那只怪兽送去墓地，这张卡的攻击力上升自己场上的「龙宝龙」数量×1000。不是的场合，翻开的卡回到卡组最下面。
local s,id,o=GetID()
-- 初始化卡片效果：注册①召唤成功检索效果与②起动翻卡顶加攻效果
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤的场合才能发动。从卡组把1只4星以下的龙族·炎属性怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己主要阶段才能发动。自己卡组最上面的卡翻开。翻开的卡是龙族·炎属性怪兽的场合，那只怪兽送去墓地，这张卡的攻击力上升自己场上的「龙宝龙」数量×1000。不是的场合，翻开的卡回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"翻卡顶"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 定义检索筛选函数：4星以下、龙族、炎属性且可加入手卡的怪兽
function s.filter(c)
	return c:IsLevelBelow(4) and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToHand()
end
-- 定义①效果的目标函数：检查卡组是否存在可检索目标并登记检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己卡组存在至少1只符合条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数：从卡组选择1只满足条件的怪兽加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送提示信息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己卡组选择1只符合条件的怪兽
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 以效果原因将所选怪兽加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义场上「龙宝龙」筛选函数：表侧表示且卡号等于自身（11590299）
function s.cfilter(c)
	return c:IsFaceup() and c:IsCode(id)
end
-- 定义②效果的目标函数：检查自己场上是否有表侧表示「龙宝龙」且自己可从卡组顶送墓1张卡
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己场上存在表侧表示「龙宝龙」且卡组顶1张可被送去墓地（注：严格按卡文亦可存在仅确认卡组顶的情况，脚本按常规要求可送墓）
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil) and Duel.IsPlayerCanDiscardDeck(tp,1) end
end
-- 定义②效果的处理函数：翻开自己卡组最上面的卡，是龙族·炎属性怪兽则送墓并按场上「龙宝龙」数量×1000提升自身攻击力，否则放回卡组最下面
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 效果处理时再次确认玩家可从卡组顶送去墓地1张卡，否则终止处理
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 公开确认（翻开）自己卡组最上方的1张卡
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上方1张卡组成的卡片组 g
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	if tc:IsRace(RACE_DRAGON) and tc:IsAttribute(ATTRIBUTE_FIRE) then
		-- 禁用下一次操作的洗卡检测，确保后续送墓不会打乱卡组顺序
		Duel.DisableShuffleCheck()
		-- 以翻开卡组的效果原因（REASON_EFFECT+REASON_REVEAL）将翻开的怪兽送去墓地，若送墓失败或未进入墓地则不执行后续加攻
		if Duel.SendtoGrave(tc,REASON_EFFECT+REASON_REVEAL)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
		-- 计算攻击力上升值：表侧表示「龙宝龙」数量×1000（小瑕疵：此处使用 c:GetControler() 而非 tp，若连锁处理前控制权转移会改为统计新控制者场上的数量）
		local atk=Duel.GetMatchingGroupCount(s.cfilter,c:GetControler(),LOCATION_ONFIELD,0,nil)*1000
		if c:IsRelateToEffect(e) and c:IsFaceup() and atk>0 then
			-- 这张卡的攻击力上升自己场上的「龙宝龙」数量×1000（[真缺陷 / YGO401] 第63行 SetReset 缺少 +RESET_DISABLE，被无限泡影/效果遮蒙者等临时无效结束后加攻会错误回弹）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			-- [真缺陷 / YGO401] 仅作用于自身的攻击力上升效果 e2（owner==handler）未在 SetReset 中包含 RESET_DISABLE。按官方「ドラ・ドラ」补充裁定（cid=20207）与 FAQ 18191，该卡离场、变为里侧或效果被无效时加攻均应失去适用且不再恢复；由于该效果无回合结束重置，缺少 RESET_DISABLE 会导致无限泡影/效果遮蒙者等临时无效在结束阶段解除后加攻错误回弹，应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE。
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(atk)
			c:RegisterEffect(e2)
		end
	else
		-- 将不符合条件的翻开卡片移至自己卡组最下面（SEQ_DECKBOTTOM）
		Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
	end
end
