--王墓の罠
-- 效果：
-- ①：从对方墓地往自己场上有不死族怪兽特殊召唤时，以场上2张卡为对象才能发动。那些卡破坏。
function c80955168.initial_effect(c)
	-- ①：从对方墓地往自己场上有不死族怪兽特殊召唤时，以场上2张卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c80955168.condition)
	e1:SetTarget(c80955168.target)
	e1:SetOperation(c80955168.activate)
	c:RegisterEffect(e1)
end
-- 筛选满足以下条件的卡片：表侧表示、上一个位置是墓地、上一个控制者是对方、当前控制者是自己且种族为不死族。
function c80955168.cfilter(c,tp)
	return c:IsFaceup() and c:IsPreviousLocation(LOCATION_GRAVE) and c:IsPreviousControler(1-tp)
		and c:IsControler(tp) and c:IsRace(RACE_ZOMBIE)
end
-- 检查特殊召唤成功事件中的卡片组eg内是否存在至少1张满足cfilter条件的卡（即从对方墓地往自己场上特殊召唤的不死族怪兽）。
function c80955168.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c80955168.cfilter,1,nil,tp)
end
-- 发动时检查与对象处理：验证转对象候选卡、确认场上除本卡外至少有2张可取对象的卡、选择2张破坏对象并登记破坏操作信息。注：第23行chkc分支缺少自身排除存在缺陷。
function c80955168.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数chk==0及SelectTarget排除e:GetHandler()不一致；原因在于未同步排除本卡自身，实际影响是遇到暗迁士等转移对象效果时可能非法将对象转移至本卡自身，应改为 if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsOnField() end
	-- 发动条件检查：确认双方场上除本卡自身外至少存在2张可以作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,e:GetHandler()) end
	-- 向己方玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方从双方场上选择2张除本卡自身外的卡作为本效果的破坏对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,2,e:GetHandler())
	-- 设置当前连锁的操作信息：类型为破坏（CATEGORY_DESTROY），目标为选中的g，数量为2。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
-- 效果处理：筛选仍与本效果保持联系的对象卡并将其破坏。
function c80955168.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁对象卡片组中获取仍与当前效果e保持联系（未离场或重新入场）的卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 将这些仍与效果有联系的对象卡以效果破坏（REASON_EFFECT）方式破坏送去墓地。
	Duel.Destroy(g,REASON_EFFECT)
end
