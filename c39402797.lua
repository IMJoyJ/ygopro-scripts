--トライデント・ドラギオン
-- 效果：
-- 龙族调整＋调整以外的龙族怪兽1只以上
-- 这张卡不用同调召唤不能特殊召唤。
-- ①：这张卡同调召唤时，以自己场上最多2张其他卡为对象才能发动。那些自己的卡破坏。这张卡在这个回合在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击。
function c39402797.initial_effect(c)
	-- 为这张卡添加同调召唤手续：使用1只龙族调整＋1只以上调整以外的龙族怪兽进行同调召唤。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_DRAGON),aux.NonTuner(Card.IsRace,RACE_DRAGON),1)
	c:EnableReviveLimit()
	-- 对应效果原文：「这张卡不用同调召唤不能特殊召唤。」（不可复制、不会被无效的特殊召唤条件限制）。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将特殊召唤条件限定为仅允许通过同调召唤（SUMMON_TYPE_SYNCHRO）的方式特殊召唤（aux.synlimit）。
	e1:SetValue(aux.synlimit)
	c:RegisterEffect(e1)
	-- 对应效果原文：「①：这张卡同调召唤时，以自己场上最多2张其他卡为对象才能发动。那些自己的卡破坏。这张卡在这个回合在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击。」
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(39402797,0))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c39402797.descon)
	e2:SetTarget(c39402797.destg)
	e2:SetOperation(c39402797.desop)
	c:RegisterEffect(e2)
end
-- 发动条件检查：确认这张卡是以同调召唤（SUMMON_TYPE_SYNCHRO）的方式特殊召唤成功的。
function c39402797.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 目标选择与发动检查函数：在chk==0时确认自己场上除自身外存在至少1张可作为对象的卡；发动时选择1~2张作为对象并设置破坏操作信息（注意chkc分支存在漏排除自身的脚本缺陷）。
function c39402797.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验 if chkc then 仅检查了 chkc:IsOnField() and chkc:IsControler(tp)，漏写了自身排除条件（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除自身及卡文「自己场上最多2张其他卡」不一致。实际影响：遇到「暗迁士 黑曜」等转移对象效果时，可能错误地将对象转移至「三叉戟龙军王」自身。正确写法应补充 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) end
	-- chk==0发动前检查：确认以自己视角在自己场上（LOCATION_ONFIELD, 0）除这张卡自身外存在至少1张可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 向自己发送选择提示信息：请选择要破坏的卡（HINTMSG_DESTROY）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在自己场上除这张卡自身外选择1~2张卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,2,e:GetHandler())
	-- 向引擎登记本连锁的操作信息：预计将所选对象卡片组g（数量为g:GetCount()）进行破坏（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果处理函数：筛选出仍与本效果有联系的对象卡并破坏，若实际破坏数量大于0且这张卡仍表侧表示并与本效果有联系，则赋予本回合额外攻击次数。
function c39402797.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的对象卡片组（CHAININFO_TARGET_CARDS）中筛选出仍然与本效果有联系（IsRelateToEffect）的卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local c=e:GetHandler()
	-- 以效果原因（REASON_EFFECT）破坏筛选后的对象卡，并将实际破坏成功的卡数量记为ct。
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 对应效果原文：「这张卡在这个回合在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击。」（通过EFFECT_EXTRA_ATTACK设置额外攻击次数为ct，持续到回合结束）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(ct)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
