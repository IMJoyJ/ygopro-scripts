--ザ・キックマン
-- 效果：
-- 这张卡特殊召唤成功时，可以将1张存在于自己墓地里的装备魔法卡装备在这张卡身上。
function c90407382.initial_effect(c)
	-- 这张卡特殊召唤成功时，可以将1张存在于自己墓地里的装备魔法卡装备在这张卡身上。【脚本缺陷 YGO382】filter 与 eqop 均未校验 not c:IsForbidden()（禁止令裁定），且 eqop 缺少对自身表侧关联与魔陷区空位的复查。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(90407382,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c90407382.eqtg)
	e1:SetOperation(c90407382.eqop)
	c:RegisterEffect(e1)
end
-- 装备魔法过滤函数：判定卡片是否为装备魔法且能以 ec 为合法装备对象。【脚本缺陷 YGO382】缺少 not c:IsForbidden() 校验；若该装备魔法受禁止令影响（STATUS_FORBIDDEN），由于 ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，仍会被错误选作对象并装备上场，应补充 and not c:IsForbidden()。
function c90407382.filter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- ①效果的目标检查与取对象函数：校验或选择自己墓地1张符合条件的装备魔法卡作为对象。
function c90407382.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c90407382.filter(chkc,e:GetHandler()) end
	-- 发动条件检查之一：确认自己魔法与陷阱区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检查之二：确认自己墓地存在至少1张可装备给本卡的装备魔法卡可供作为对象（同样受 filter 缺少 not c:IsForbidden() 缺陷影响）。
		and Duel.IsExistingTarget(c90407382.filter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	-- 向发动玩家提示选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家选择自己墓地1张符合 filter 条件的装备魔法卡作为效果对象。
	local g=Duel.SelectTarget(tp,c90407382.filter,tp,LOCATION_GRAVE,0,1,1,nil,e:GetHandler())
	-- 登记当前连锁涉及从墓地移动对象卡 g 的操作信息（CATEGORY_LEAVE_GRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ①效果的处理函数：获取自身与对象装备魔法卡，在对象仍与效果关联时执行装备。【脚本缺陷 YGO382】缺少 not tc:IsForbidden() 检查（以及缺少对自身 c:IsFaceup()/c:IsRelateToEffect(e) 与魔陷区空位的稳健校验）。
function c90407382.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁指定的唯一对象卡（墓地的装备魔法）。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象装备魔法卡 tc 作为发动玩家的装备卡装备给本卡 c。【脚本缺陷 YGO382】墓地卡经 Duel.Equip 置入场上前缺少 not tc:IsForbidden() 校验；经核实 ocgcore operations.cpp 中 field::equip 不会检查 STATUS_FORBIDDEN，若 tc 受「禁止令」宣言影响仍会被错误装备上场，违背禁止令裁定（fid=14185/14310）。正确写法应在 filter 中加上 and not c:IsForbidden() 并在 eqop 中复查 not tc:IsForbidden()。
		Duel.Equip(tp,tc,c)
	end
end
