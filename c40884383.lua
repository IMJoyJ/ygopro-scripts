--凶悪犯－チョップマン
-- 效果：
-- 这张卡反转召唤成功时，可以从自己墓地里选择1张装备魔法卡装备在这张卡身上。
function c40884383.initial_effect(c)
	-- 这张卡反转召唤成功时，可以从自己墓地里选择1张装备魔法卡装备在这张卡身上。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40884383,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	e1:SetTarget(c40884383.eqtg)
	e1:SetOperation(c40884383.eqop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选出装备魔法卡（TYPE_EQUIP）且能以参数怪兽ec为合法装备目标（CheckEquipTarget）的卡；【脚本缺陷 YGO382】缺少 not c:IsForbidden() 校验，被「禁止令」宣言的卡仍会通过筛选。
function c40884383.filter(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- 对象合法性及发动检查函数：供效果转移（chkc分支）与发动前判定（chk==0分支）使用。
function c40884383.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c40884383.filter(chkc,e:GetHandler()) end
	-- 检查自己魔法与陷阱区域（LOCATION_SZONE）是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地（LOCATION_GRAVE）中是否存在至少1张满足filter且可成为效果对象的装备魔法卡。
		and Duel.IsExistingTarget(c40884383.filter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	-- 向自己（tp）发送选择提示：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地选择1张满足filter的装备魔法卡作为本效果的对象（chkc/Target）。
	local g=Duel.SelectTarget(tp,c40884383.filter,tp,LOCATION_GRAVE,0,1,1,nil,e:GetHandler())
	-- 设置操作信息：告知引擎本次连锁涉及1张卡离开墓地（CATEGORY_LEAVE_GRAVE），供「王家长眠之谷」等效果检测。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- 效果处理函数：获取目标装备魔法卡，若仍与效果关联则尝试将其装备给自身（e:GetHandler()）。
function c40884383.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选择的唯一目标卡（墓地中的装备魔法卡）。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 【脚本缺陷 YGO382】将目标装备魔法卡tc从墓地装备给自身c，但filter与本处均缺少 not c:IsForbidden() 校验。ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，违背禁止令裁定（fid=14185/14310），会导致被「禁止令」宣言的装备卡仍被错误装备；此外此处也未校验 c:IsRelateToEffect(e) 与 c:IsFaceup()。正确做法是在 filter 中补上 and not c:IsForbidden()，并在装备前校验双方状态（如 not tc:IsForbidden() 及 c 是否表侧在场）。
		Duel.Equip(tp,tc,c)
	end
end
