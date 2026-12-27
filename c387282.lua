--ガガガシスター
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡召唤成功时才能发动。从卡组把1张「我我我」魔法·陷阱卡加入手卡。
-- ②：以这张卡以外的自己场上1只「我我我」怪兽为对象才能发动。那只怪兽和这张卡直到回合结束时变成那2只的等级合计的等级。
function c387282.initial_effect(c)
	-- ①：这张卡召唤成功时才能发动。从卡组把1张「我我我」魔法·陷阱卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(387282,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c387282.thtg)
	e1:SetOperation(c387282.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以这张卡以外的自己场上1只「我我我」怪兽为对象才能发动。那只怪兽和这张卡直到回合结束时变成那2只的等级合计的等级。（脚本缺陷[YGO304]：c387282.lvtg的if chkc then缺少chkc~=e:GetHandler()自身排除）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(387282,1))  --"等级变化"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,387282)
	e2:SetTarget(c387282.lvtg)
	e2:SetOperation(c387282.lvop)
	c:RegisterEffect(e2)
end
-- 定义检索筛选函数c387282.thfilter：检查卡c是否为「我我我」（0x54）魔法·陷阱卡且可以加入手卡
function c387282.thfilter(c)
	return c:IsSetCard(0x54) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- 定义①效果的Target函数c387282.thtg：检查卡组是否存在符合检索条件的卡并登记CATEGORY_TOHAND操作信息
function c387282.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在chk==0时检查自己卡组中是否存在至少1张满足c387282.thfilter条件的「我我我」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c387282.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的加入手卡操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的Operation函数c387282.thop：从卡组选择1张「我我我」魔法·陷阱卡加入手卡并给对方确认
function c387282.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张满足c387282.thfilter条件的「我我我」魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,c387282.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方玩家确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义②效果的筛选函数c387282.filter：检查卡c是否为表侧表示、拥有正等级且卡名含有「我我我」（0x54）的怪兽
function c387282.filter(c)
	return c:IsFaceup() and c:GetLevel()>0 and c:IsSetCard(0x54)
end
-- 定义②效果的Target函数c387282.lvtg：选择自己场上除本卡外的1只表侧「我我我」怪兽为对象（脚本缺陷[YGO304]：第44行if chkc then漏掉了排除本卡自身）
function c387282.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [确认缺陷/YGO304] 对象转移校验if chkc then缺少自身排除条件。错误原因：本行仅校验chkc位于自己怪兽区且满足filter，未与下方Duel.IsExistingTarget/Duel.SelectTarget一致地排除e:GetHandler()。实战影响：暗迁士等改变对象的效果可能将本效果的对象非法转移到「我我我妹妹」自身，违背卡文「以这张卡以外的自己场上1只『我我我』怪兽为对象」的限定，并在结算时把自身等级翻倍且重复施加两次等级变更效果。正确思路：补充chkc~=e:GetHandler()条件。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c387282.filter(chkc) end
	-- 在chk==0时检查自己怪兽区是否存在至少1只除本卡自身（e:GetHandler()）外可被取对象的表侧「我我我」怪兽
	if chk==0 then return Duel.IsExistingTarget(c387282.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己发送选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家在自己怪兽区中选择1只除本卡自身外的表侧「我我我」怪兽作为发动对象
	Duel.SelectTarget(tp,c387282.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 定义②效果的Operation函数c387282.lvop：若本卡与对象怪兽均仍有效且表侧，计算两者的等级合计并为双方注册直到回合结束时变更为该等级的效果
function c387282.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的发动对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local lv=c:GetLevel()+tc:GetLevel()
		-- 那只怪兽和这张卡直到回合结束时变成那2只的等级合计的等级。（构建不可被无效的等级变更单卡效果，先注册给本卡c再克隆注册给对象tc，在回合结束或离场等标准条件时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		tc:RegisterEffect(e2)
	end
end
