--ファントム・オブ・カオス
-- 效果：
-- ①：1回合1次，以自己墓地1只效果怪兽为对象才能发动。那只怪兽除外，这张卡直到结束阶段当作和那只怪兽同名卡使用，得到相同的原本攻击力和效果。
-- ②：这张卡的战斗发生的对对方的战斗伤害变成0。
local s,id,o=GetID()
-- 初始化卡片效果：注册①效果（1回合1次起动效果，除外墓地效果怪兽并复制其卡名、原本攻击力和效果）与②效果（自身战斗发生的对对方的战斗伤害变成0）。
function c30312361.initial_effect(c)
	-- ①：1回合1次，以自己墓地1只效果怪兽为对象才能发动。那只怪兽除外，这张卡直到结束阶段当作和那只怪兽同名卡使用，得到相同的原本攻击力和效果。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30312361,0))  --"复制效果"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c30312361.cost)
	e1:SetTarget(c30312361.target)
	e1:SetOperation(c30312361.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡的战斗发生的对对方的战斗伤害变成0。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_NO_BATTLE_DAMAGE)
	c:RegisterEffect(e2)
end
-- 发动代价函数：借助 FlagEffect 确保此卡即使复制了同名效果，在同一张表侧表示状态下每回合也只能发动1次（离场/里侧重置或回合结束清除标记）。
function c30312361.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(30312361)==0 end
	e:GetHandler():RegisterFlagEffect(30312361,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 过滤函数：筛选可被除外的效果怪兽。
function c30312361.filter(c)
	return c:IsType(TYPE_EFFECT) and c:IsAbleToRemove()
end
-- 取对象与操作信息函数：校验并选择自己墓地1只可除外的效果怪兽作为对象，并登记除外操作信息。
function c30312361.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c30312361.filter(chkc) end
	-- 发动检查：确认自己墓地至少存在1只可除外的效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(c30312361.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只可除外的效果怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c30312361.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记将对象怪兽从自己墓地除外的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
end
-- 效果处理函数：将对象怪兽表侧除外且自身仍在场表侧表示时，直到结束阶段复制其原本卡名、原本攻击力与效果，并注册结束阶段统一重置的持续效果 e3。
function c30312361.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地目标怪兽。
	local tc=Duel.GetFirstTarget()
	-- 校验对象怪兽仍与效果关联并成功表侧除外（数量为1），同时自身仍与效果关联且处于表侧表示。
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)==1 and c:IsRelateToEffect(e) and c:IsFaceup() then
		local code=tc:GetOriginalCode()
		local ba=tc:GetBaseAttack()
		-- 调用 aux.BecomeOriginalCode 使自身直到结束阶段将卡名当作目标怪兽的原始卡名使用。
		local e1=aux.BecomeOriginalCode(c,tc)
		-- 得到相同的原本攻击力（通过 EFFECT_SET_BASE_ATTACK_FINAL 将自身原本攻击力设为目标怪兽的原本攻击力 ba，并持有 e1 引用供结束阶段统一重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		-- 【静态分析 YGO401 核查：误报/不适用】官方 OCG FAQ 18191 针对的是仅作用于自身的攻守增减效果，混沌幻影不在该清单内；本卡为复制同名、原本攻击力与效果的特殊效果，且经典裁定下复制后的原本攻击力不会因后续技能抽取等效果无效而归零。此外 e2 通过 LabelObject 与 e1、e3（s.rstop）组成重置引用链，若移除 EFFECT_FLAG_CANNOT_DISABLE 并添加 RESET_DISABLE，不仅违背裁定，还会导致中途被无效时 e2 提前重置破坏 s.rstop 的引用链。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e2:SetLabelObject(e1)
		e2:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
		e2:SetValue(ba)
		c:RegisterEffect(e2)
		local cid=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
		-- 注册仅用于结束阶段清理复制效果的持续效果 e3，通过 Label 保存 CopyEffect 返回的 cid、通过 LabelObject 保存 e2，在结束阶段调用 s.rstop 统一重置。
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(1162)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCountLimit(1)
		e3:SetRange(LOCATION_MZONE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e3:SetLabel(cid)
		e3:SetLabelObject(e2)
		e3:SetOperation(s.rstop)
		c:RegisterEffect(e3)
	end
end
-- 结束阶段重置处理函数：撤销复制的效果、重置受 RESET_DISABLE 影响的效果并手动重置 e1 与 e2，最后给出选择与提示动画。
function s.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local cid=e:GetLabel()
	c:ResetEffect(cid,RESET_COPY)
	c:ResetEffect(RESET_DISABLE,RESET_EVENT)
	local e2=e:GetLabelObject()
	local e1=e2:GetLabelObject()
	e1:Reset()
	e2:Reset()
	-- 高亮选择自身卡片以向双方提示正在执行重置处理。
	Duel.HintSelection(Group.FromCards(c))
	-- 向对方玩家提示效果重置描述（字符串 1162）。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
