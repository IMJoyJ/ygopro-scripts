--玄翼竜 ブラック・フェザー
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 1回合1次，战斗或者卡的效果让自己受到伤害时才能发动。从自己卡组上面把最多5张卡送去墓地。这个效果送去墓地的卡之中有怪兽卡的场合，这张卡的攻击力上升400。
function c60992105.initial_effect(c)
	-- 同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 1回合1次，战斗或者卡的效果让自己受到伤害时才能发动。从自己卡组上面把最多5张卡送去墓地。（注：真实缺陷 YGO316，e1 注册时完全省略了 SetCategory，未声明 CATEGORY_DECKDES，与第 25 行顶层无条件 SetOperationInfo(0,CATEGORY_DECKDES,...) 不一致）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(60992105,0))  --"卡组送去墓地"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1)
	e1:SetCondition(c60992105.condition)
	e1:SetTarget(c60992105.target)
	e1:SetOperation(c60992105.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：受到伤害的玩家（ep）是这张卡的控制者（tp）自己时才能发动
function c60992105.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp
end
-- 目标设置函数（target）：发动可行性检查确认能从卡组顶送墓至少1张，并设置 CATEGORY_DECKDES 操作信息
function c60992105.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：判断自己是否能将卡组最上面1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
	-- 设置当前连锁的操作信息：声明将从自己卡组送去墓地（真实缺陷 YGO316：target 顶层无条件调用了 SetOperationInfo 声明 CATEGORY_DECKDES，但效果 e1 完全省略了 SetCategory；导致依赖 Effect:IsHasCategory(CATEGORY_DECKDES) 的判定无法识别该效果包含卡组送墓分类，且上升攻击力的处理也未声明 CATEGORY_ATKCHANGE。正确写法应在 e1 注册时补充 e1:SetCategory(CATEGORY_DECKDES) 或 CATEGORY_DECKDES+CATEGORY_ATKCHANGE）
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
end
-- 过滤器：检查卡片当前是否位于墓地且为怪兽卡
function c60992105.filter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_MONSTER)
end
-- 效果处理函数：根据自己卡组剩余数量（上限5张）准备可选宣言数字列表 1~ct
function c60992105.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己卡组中当前剩余的卡片数量
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	if ct==0 then return end
	if ct>5 then ct=5 end
	local t={}
	for i=1,ct do t[i]=i end
	-- 向自己提示「请选择要送去墓地的数量」
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(60992105,1))  --"请选择要送去墓地的数量"
	-- 让自己在 1 到上限（最多5张）之间宣言要从卡组上面送去墓地的卡的数量
	local ac=Duel.AnnounceNumber(tp,table.unpack(t))
	-- 以效果将自己卡组最上面的宣言数量（ac）张卡送去墓地
	Duel.DiscardDeck(tp,ac,REASON_EFFECT)
	-- 获取上一步从卡组送去墓地实际操作到的卡片组
	local g=Duel.GetOperatedGroup()
	if g:IsExists(c60992105.filter,1,nil) and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这个效果送去墓地的卡之中有怪兽卡的场合，这张卡的攻击力上升400。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(400)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
