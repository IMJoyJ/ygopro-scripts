--イタズラの大精霊ハロ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。这张卡在自己场上表侧表示存在的场合，对方从以下效果选1个，自己让那个效果适用。
-- ●这张卡的攻击力上升自己墓地的恶魔族怪兽数量×800。
-- ●给与对方为自己墓地的恶魔族怪兽数量×500伤害。
-- ②：这张卡被战斗·效果破坏的场合才能发动。对方场上1只怪兽送去墓地。
local s,id,o=GetID()
-- 卡片效果注册入口：注册①召唤/特殊召唤时的二选一适用效果与②被战斗/效果破坏时的送墓效果
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。这张卡在自己场上表侧表示存在的场合，对方从以下效果选1个，自己让那个效果适用。（与 e2 克隆共同覆盖召唤与特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"攻击力上升或者给予伤害"
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.actg)
	e1:SetOperation(s.acop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡被战斗·效果破坏的场合才能发动。对方场上1只怪兽送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"对手怪兽送墓"
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.tgcon)
	e3:SetTarget(s.tgtg)
	e3:SetOperation(s.tgop)
	c:RegisterEffect(e3)
end
-- ①效果发动检测函数：确认自己墓地存在至少1只恶魔族怪兽
function s.actg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只恶魔族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsRace,tp,LOCATION_GRAVE,0,1,nil,RACE_FIEND) end
end
-- ①效果处理函数：若自身仍关联且在自己场上表侧表示，统计墓地恶魔族怪兽数量并让对方从攻升或烧血两项中选1项适用
function s.acop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() or c:IsControler(1-tp) then return end
	-- 统计当前自己墓地中恶魔族怪兽的数量
	local ct=Duel.GetMatchingGroupCount(Card.IsRace,tp,LOCATION_GRAVE,0,nil,RACE_FIEND)
	if ct==0 then return end
	-- 让对方玩家在「攻击力上升」与「给与伤害」两个选项中选择1个
	local res=Duel.SelectOption(1-tp,aux.Stringid(id,2),aux.Stringid(id,3))  --"攻击力上升/伤害给与"
	if res==0 then
		-- ●这张卡的攻击力上升自己墓地的恶魔族怪兽数量×800。（注意：第48行 SetReset 缺少 RESET_DISABLE，见第48行诊断）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 真实缺陷（YGO401）：e1 为本卡自身发动效果赋予自身的攻击力上升效果（owner==handler==c），SetReset 未包含 +RESET_DISABLE。按官方 OCG FAQ 18191 及 ocgcore 源码（effect.cpp:76、field.cpp:2065-2066、card.cpp:1749-1750），当哈洛之后受到无限泡影/效果遮蒙者等临时无效效果影响时，无效期间攻升虽暂不适用，但 e1 不会被重置清除；等到回合结束临时无效解除后，攻击力会错误回弹至上升后的数值（正确裁定为永久归位且不再恢复）。建议改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(ct*800)
		c:RegisterEffect(e1)
	elseif res==1 then
		-- ●给与对方为自己墓地的恶魔族怪兽数量×500伤害。
		Duel.Damage(1-tp,ct*500,REASON_EFFECT)
	end
end
-- ②效果发动条件函数：确认本卡是被效果破坏或战斗破坏
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return r&(REASON_EFFECT+REASON_BATTLE)~=0
end
-- ②效果发动检测函数：确认对方怪兽区存在至少1只怪兽并登记送墓操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区全部怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(nil,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 登记送去墓地操作信息：预计将对方怪兽区1只怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ②效果处理函数：不取对象选择对方场上1只怪兽提示并送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取当前对方怪兽区全部怪兽
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if g:GetCount()==0 then return end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:Select(tp,1,1,nil)
	-- 对选中的怪兽播放被选择的高亮提示动画
	Duel.HintSelection(sg)
	-- 以效果原因将选中的1只对方怪兽送去墓地
	Duel.SendtoGrave(sg,REASON_EFFECT)
end
