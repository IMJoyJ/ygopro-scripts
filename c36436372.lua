--ギミック・パペット－リトル・ソルジャーズ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，把和这张卡等级不同的1只「机关傀儡」怪兽从卡组送去墓地才能发动。这张卡的等级变成和送去墓地的怪兽相同。
-- ②：把墓地的这张卡除外，以自己场上最多2只「机关傀儡」怪兽为对象才能发动。那些怪兽的等级直到回合结束时上升4星。
local s,id,o=GetID()
-- 注册卡片效果：定义①效果（e1/e2，召唤·特殊召唤成功的场合堆墓「机关傀儡」变更自身等级）及②效果（e3，除外墓地的自身使自己场上最多2只「机关傀儡」等级上升4）
function s.initial_effect(c)
	-- ①：这张卡召唤的场合，把和这张卡等级不同的1只「机关傀儡」怪兽从卡组送去墓地才能发动。这张卡的等级变成和送去墓地的怪兽相同。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"送墓等级变化"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.lvcost)
	e1:SetOperation(s.lvop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：把墓地的这张卡除外，以自己场上最多2只「机关傀儡」怪兽为对象才能发动。那些怪兽的等级直到回合结束时上升4星。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"等级上升"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 设置发动代价为将墓地的这张卡除外（aux.bfgcost）
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.uptg)
	e3:SetOperation(s.upop)
	c:RegisterEffect(e3)
end
-- 过滤条件：等级不是lv、等级1以上（排除无等级怪兽）且卡名含「机关傀儡」(0x1083)、可作为代价送去墓地的怪兽
function s.costfilter(c,lv)
	return not c:IsLevel(lv) and c:IsLevelAbove(1) and c:IsSetCard(0x1083) and c:IsAbleToGraveAsCost()
end
-- ①效果的代价函数：记录自身当前等级，校验卡组中是否存在符合条件的怪兽，选择1只送去墓地并把该怪兽的等级存入Label
function s.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local lv=e:GetHandler():GetLevel()
	-- 发动前校验（chk==0）：卡组中是否存在与当前自身等级不同且可作为代价送墓的「机关傀儡」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK,0,1,nil,lv) end
	-- 向发动玩家tp发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp从自己卡组中选择1只等级与自身不同的「机关傀儡」怪兽
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK,0,1,1,nil,lv)
	-- 将选中的怪兽作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(g:GetFirst():GetLevel())
end
-- ①效果的处理函数：若自身仍与效果相关联、表侧表示且等级与Label不同，则赋予自身变更等级为Label的效果
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lv=e:GetLabel()
	if c:IsRelateToEffect(e) and c:IsFaceup() and not c:IsLevel(lv) then
		-- 这张卡的等级变成和送去墓地的怪兽相同。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 过滤条件：表侧表示、等级1以上且卡名含「机关傀儡」(0x1083)的怪兽
function s.upfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(1) and c:IsSetCard(0x1083)
end
-- ②效果的目标函数：检查并选择自己怪兽区1~2只表侧表示且有等级的「机关傀儡」怪兽作为对象（注意第57行chkc校验存在缺陷）
function s.uptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷·YGO304】对象转移校验缺少单侧控制者限定（chkc:IsControler(tp)），且使用了chkc:IsOnField()而非chkc:IsLocation(LOCATION_MZONE)，与同函数chk==0/SelectTarget仅限定自己怪兽区矛盾；在暗迁士等转对象效果处理时可能将对象错误转移到对方场上的「机关傀儡」怪兽。应改为 chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.upfilter(chkc)
	if chkc then return chkc:IsOnField() and s.upfilter(chkc) and chkc~=e:GetHandler() end
	-- 发动前校验（chk==0）：自己怪兽区是否存在至少1只可成为对象的表侧表示「机关傀儡」怪兽
	if chk==0 then return Duel.IsExistingTarget(s.upfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家tp发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp从自己怪兽区选择1~2只满足upfilter的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.upfilter,tp,LOCATION_MZONE,0,1,2,nil)
end
-- ②效果的处理函数：获取仍与本连锁相关联的对象怪兽，对其中每只表侧表示怪兽赋予直到回合结束时等级上升4的效果
function s.upop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中所有仍与本效果保持关联的对象卡片组
	local sg=Duel.GetTargetsRelateToChain()
	if #sg==0 then return end
	-- 遍历所有仍与本效果关联的对象怪兽
	for tc in aux.Next(sg) do
		if tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
			-- 那些怪兽的等级直到回合结束时上升4星。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_LEVEL)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e1:SetValue(4)
			tc:RegisterEffect(e1)
		end
	end
end
