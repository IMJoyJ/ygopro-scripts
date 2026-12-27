--デルタトライ
-- 效果：
-- 这张卡战斗破坏对方怪兽的场合，从下面效果选择1个发动。
-- ●选择自己墓地存在的1只可以装备的同盟怪兽给这张卡装备。
-- ●选择自己场上表侧表示存在的1只机械族·光属性怪兽回到卡组，从自己卡组抽1张卡。
function c12079734.initial_effect(c)
	-- 这张卡战斗破坏对方怪兽的场合，从下面效果选择1个发动。●选择自己墓地存在的1只可以装备的同盟怪兽给这张卡装备。●选择自己场上表侧表示存在的1只机械族·光属性怪兽回到卡组，从自己卡组抽1张卡。（注：依官方FAQ，此效果在伤害步骤结束时必发，但脚本第9行误写为选发EFFECT_TYPE_TRIGGER_O，属真实缺陷；且第60行缺少IsForbidden校验，见相关注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12079734,0))  --"选择效果"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	-- 绑定发动条件aux.bdocon：确认这张卡仍与本次战斗相关且战斗破坏的是对方怪兽
	e1:SetCondition(aux.bdocon)
	e1:SetTarget(c12079734.target)
	e1:SetOperation(c12079734.operation)
	c:RegisterEffect(e1)
end
c12079734.has_text_type=TYPE_UNION
-- ●选择项1的墓地同盟怪兽过滤函数：检查是否为同盟怪兽、可装备于ec且满足同盟装备条件（注：未检查not c:IsForbidden()）
function c12079734.filter1(c,ec)
	-- 判定目标卡为同盟怪兽（TYPE_UNION）、满足CheckUnionTarget(ec)且满足aux.CheckUnionEquip(c,ec)
	return c:IsType(TYPE_UNION) and c:CheckUnionTarget(ec) and aux.CheckUnionEquip(c,ec)
end
-- ●选择项2的场上怪兽过滤函数：表侧表示、机械族、光属性且可以返回卡组
function c12079734.filter2(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAbleToDeck()
end
-- 发动效果的target函数（前半）：在重新检验对象时，根据所选分支e:GetLabel()分别验证墓地同盟怪兽或自己场上表侧机械族·光属性怪兽
function c12079734.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then
		if e:GetLabel()==0 then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c12079734.filter1(chkc,c)
		else return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c12079734.filter2(chkc) end
	end
	-- 检查选项1的前置条件：自己魔法与陷阱区域至少有1个空位
	local b1=Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查选项1的对象条件：自己墓地是否存在至少1只可作为对象装备给这张卡的同盟怪兽
		and Duel.IsExistingTarget(c12079734.filter1,tp,LOCATION_GRAVE,0,1,nil,c)
	-- 检查选项2的条件：自己场上是否存在至少1只可作为对象的表侧表示机械族·光属性怪兽，且自己可以抽1张卡
	local b2=Duel.IsExistingTarget(c12079734.filter2,tp,LOCATION_MZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,1)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个选项均可发动时，让玩家在「同盟怪兽给这张卡装备」与「回到卡组并抽卡」之间选择1个
		op=Duel.SelectOption(tp,aux.Stringid(12079734,1),aux.Stringid(12079734,2))  --"同盟怪兽给这张卡装备/回到卡组并抽卡"
	elseif b1 then
		-- 仅选项1可发动时，弹出并选择「同盟怪兽给这张卡装备」
		op=Duel.SelectOption(tp,aux.Stringid(12079734,1))  --"同盟怪兽给这张卡装备"
	-- 仅选项2可发动时，弹出并选择「回到卡组并抽卡」并将选项编号偏移为1
	else op=Duel.SelectOption(tp,aux.Stringid(12079734,2))+1 end  --"回到卡组并抽卡"
	e:SetLabel(op)
	if op==0 then
		-- 向自己发送「请选择要装备的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家从自己墓地选择1只符合条件的同盟怪兽作为对象
		local g=Duel.SelectTarget(tp,c12079734.filter1,tp,LOCATION_GRAVE,0,1,1,nil,c)
		e:SetCategory(0)
		-- 登记当前连锁的操作信息：涉及墓地的卡g（CATEGORY_LEAVE_GRAVE）
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	else
		-- 向自己发送「请选择要返回卡组的卡」的选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家从自己怪兽区选择1只表侧表示机械族·光属性怪兽作为对象
		local g=Duel.SelectTarget(tp,c12079734.filter2,tp,LOCATION_MZONE,0,1,1,nil)
		e:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
		-- 登记当前连锁的操作信息：将对象怪兽g返回卡组（CATEGORY_TODECK）
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
		-- 登记当前连锁的操作信息：自己抽1张卡（CATEGORY_DRAW）
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
end
-- 发动效果的operation函数：按所选分支分别执行将墓地同盟怪兽装备给这张卡（缺少IsForbidden校验），或将自己场上对象怪兽返回卡组并在成功后抽1张卡
function c12079734.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁选取的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if e:GetLabel()==0 then
		local c=e:GetHandler()
		if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e)
			-- 选项1处理前再次确认自己魔法与陷阱区域仍有可用空位
			and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
			-- 【真实缺陷 YGO382】检查同盟装备条件并尝试将墓地同盟怪兽tc装备给这张卡c，但缺少not tc:IsForbidden()校验；ocgcore的field::equip与CheckEquipTarget均不检查STATUS_FORBIDDEN，违背禁止令相关裁定（fid=14185/14310）
			and aux.CheckUnionEquip(tc,c) and Duel.Equip(tp,tc,c,false) then
			-- 装备成功后为tc赋予同盟怪兽状态（aux.SetUnionState）
			aux.SetUnionState(tc)
		end
	else
		-- 选项2处理：若对象怪兽仍与本效果关联且成功返回卡组/额外卡组则继续处理（注：依官方FAQ，处理时需确认对象仍为表侧表示）
		if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
			-- 若对象怪兽返回到了主卡组，则洗切自己的卡组
			if tc:IsLocation(LOCATION_DECK) then Duel.ShuffleDeck(tp) end
			-- 插入效果中断，使返回卡组与后续抽卡视为不同时处理
			Duel.BreakEffect()
			-- 让玩家以效果原因从自己卡组抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end
