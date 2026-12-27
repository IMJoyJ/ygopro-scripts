--聖竜ヴルミナ像
-- 效果：
-- ←1 【灵摆】 1→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己的陷阱卡的效果让怪兽特殊召唤的场合，以场上1张卡为对象才能发动。那张卡回到手卡。那之后，可以把这张卡特殊召唤。
-- 【怪兽效果】
-- 这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：对方怪兽的攻击宣言时才能发动。这张卡在自己的灵摆区域放置，那只对方怪兽回到手卡。
-- ②：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
local s,id,o=GetID()
-- 初始化卡片效果：启用灵摆属性，注册怪兽效果① e1、怪兽效果② e2 和灵摆效果① e3。
function s.initial_effect(c)
	-- 为该灵摆怪兽注册灵摆召唤及作为灵摆魔法卡发动的基础属性。
	aux.EnablePendulumAttribute(c)
	-- ①：对方怪兽的攻击宣言时才能发动。这张卡在自己的灵摆区域放置，那只对方怪兽回到手卡。（这个卡名的①的怪兽效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"对方怪兽回到手卡"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"在灵摆区域放置"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.pencon)
	e2:SetTarget(s.pentg)
	e2:SetOperation(s.penop)
	c:RegisterEffect(e2)
	-- 这个卡名的灵摆效果1回合只能使用1次。①：自己的陷阱卡的效果让怪兽特殊召唤的场合，以场上1张卡为对象才能发动。那张卡回到手卡。那之后，可以把这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"回到手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_PZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 怪兽效果①的发动条件：当前宣言攻击的怪兽必须由对方控制。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在宣言攻击的怪兽 at。
	local at=Duel.GetAttacker()
	return at:IsControler(1-tp)
end
-- 怪兽效果①的目标处理函数：校验攻击怪兽是否仍在战斗中且可回手、自己灵摆区有空位，并绑定攻击怪兽为目标声明回手信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前正在宣言攻击的怪兽 at。
	local at=Duel.GetAttacker()
	-- 发动校验：攻击怪兽仍与战斗关联且可返回手卡，并且自己灵摆区至少有1个空位。
	if chk==0 then return at:IsRelateToBattle() and at:IsAbleToHand() and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) end
	-- 将攻击怪兽 at 设置为当前连锁关联的处理对象（不取对象）。
	Duel.SetTargetCard(at)
	-- 设置当前连锁的返回手卡操作信息：预计将攻击怪兽 at 返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,at,1,0,0)
end
-- 怪兽效果①的效果处理函数：先将本卡表侧放置到自己的灵摆区，成功后若攻击怪兽仍为对方怪兽则将其返回手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认本卡与效果关联，将其表侧移动至自己的灵摆区并确认其确实位于灵摆区。
	if c:IsRelateToEffect(e) and Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) and c:IsLocation(LOCATION_PZONE) then
		-- 获取当前连锁绑定的目标怪兽 at。
		local at=Duel.GetFirstTarget()
		if at:IsControler(1-tp) and at:IsType(TYPE_MONSTER) then
			-- 以效果原因将对方攻击怪兽 at 返回手卡。
			Duel.SendtoHand(at,nil,REASON_EFFECT)
		end
	end
end
-- 怪兽效果②的发动条件：本卡破坏前位于怪兽区且当前为表侧表示（通常为额外卡组表侧）。
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽效果②的目标处理函数：校验自己灵摆区有空位，若本卡在墓地则补充离开墓地操作信息。
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己左右灵摆区是否至少有1个空位。
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_GRAVE) then
		-- 若本卡当前在墓地，则设置离开墓地的操作信息（供王家长眠之谷等判定）。
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	end
end
-- 怪兽效果②的效果处理函数：若本卡仍与效果关联则将其表侧放置到自己的灵摆区。
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将本卡表侧放置到控制者 tp 自己的灵摆区域。
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
-- 触发条件过滤函数：检查特召成功的怪兽是否是由自己（tp）发动的陷阱卡效果所特殊召唤的。
function s.cfilter(c,tp)
	local typ,se,sp=c:GetSpecialSummonInfo(SUMMON_INFO_TYPE,SUMMON_INFO_REASON_EFFECT,SUMMON_INFO_REASON_PLAYER)
	return se and typ&TYPE_TRAP~=0 and se:IsActivated() and sp==tp
end
-- 灵摆效果①的发动条件：本次特殊召唤成功的怪兽群 eg 中至少有1只满足 cfilter 条件。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 灵摆效果①的目标处理函数：校验并选择场上1张卡作为对象，声明回手与本卡特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- [诊断确认/YGO304-真缺陷] 对象转移校验分支 `if chkc then` 仅写了 `return chkc:IsAbleToHand()`，缺少位置限定 `chkc:IsOnField()`，与同函数 Duel.IsExistingTarget / Duel.SelectTarget 限定的 `LOCATION_ONFIELD` 不一致；影响：暗迁士等转移对象效果可能将对象非法转移至墓地或除外区等非场上卡片，正确思路：改为 `if chkc then return chkc:IsOnField() and chkc:IsAbleToHand() end`。
	if chkc then return chkc:IsAbleToHand() end
	-- 发动校验：检查双方场上是否存在至少1张可成为对象且可返回手卡的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向控制者 tp 发送选择要返回手卡的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让控制者 tp 从双方场上选择1张可返回手卡的卡作为对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的返回手卡操作信息：预计将对象卡 g 返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置当前连锁的特殊召唤操作信息：预计特殊召唤本卡 c；[诊断确认/YGO316-真缺陷] 此处声明了 CATEGORY_SPECIAL_SUMMON 且 spop 中确实有特殊召唤自身处理，但第35行 e3:SetCategory(CATEGORY_TOHAND) 漏标了 CATEGORY_SPECIAL_SUMMON；影响：依赖 e:IsHasCategory(CATEGORY_SPECIAL_SUMMON) 的拦截/裁定判定或 AI 识别会漏判，正确思路：改为 e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆效果①的效果处理函数：先将对象卡返回手卡，成功后若自己怪兽区有空位且满足条件，可选择将灵摆区的本卡特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡 tc。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 确认对象卡仍与效果关联，并将其以效果原因返回手卡且确认已进入手卡。
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_HAND) then
		-- 检查自己怪兽区是否有空位且本卡是否可被特殊召唤。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 确认本卡仍与效果关联且位于灵摆区，并询问玩家 tp 是否将其特殊召唤。
			and c:IsRelateToEffect(e) and c:IsLocation(LOCATION_PZONE) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否特殊召唤？"
			-- 中断当前效果，使之后的特殊召唤与前面的回手视为不同时处理（对应卡文「那之后」）。
			Duel.BreakEffect()
			-- 将灵摆区的本卡 c 以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
