--NEX
-- 效果：
-- 把自己场上表侧表示存在的1只名字带有「新空间侠」的怪兽送去墓地，当作和送去墓地的卡同名卡使用的1只4星怪兽从额外卡组特殊召唤。
function c81913510.initial_effect(c)
	-- 把自己场上表侧表示存在的1只名字带有「新空间侠」的怪兽送去墓地，当作和送去墓地的卡同名卡使用的1只4星怪兽从额外卡组特殊召唤。（真实缺陷 YGO402：e1:SetCategory只写了CATEGORY_SPECIAL_SUMMON，漏写了+CATEGORY_TOGRAVE，尽管target已调用SetOperationInfo(0,CATEGORY_TOGRAVE,...)且activate必定调用Duel.SendtoGrave）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c81913510.target)
	e1:SetOperation(c81913510.activate)
	c:RegisterEffect(e1)
end
-- 发动目标过滤器1：获取怪兽当前卡号code，筛选自己场上表侧表示的「新空间侠」（0x1f）怪兽，且额外卡组存在可特召的同名怪兽
function c81913510.filter1(c,e,tp)
	local code=c:GetCode()
	return c:IsFaceup() and c:IsSetCard(0x1f)
		-- 检查额外卡组是否存在与code同名、可无视召唤条件特召且该怪兽离场后有可用额外卡组特召位置的怪兽
		and Duel.IsExistingMatchingCard(c81913510.filter2,tp,LOCATION_EXTRA,0,1,nil,code,e,tp,c)
end
-- 额外卡组特召过滤器2：筛选卡号与code相同、可无视召唤条件特召且在mc离场后有可用额外卡组怪兽格的怪兽
function c81913510.filter2(c,code,e,tp,mc)
	-- 检查额外卡组怪兽是否同名（c:IsCode(code)）、可无视召唤条件特殊召唤（不无视苏生限制）且有可用的额外卡组出格位置
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 发动的目标函数：校验对象转移并选择自己场上1只满足filter1的怪兽为对象，登记送去墓地和从额外卡组特召的操作信息
function c81913510.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c81913510.filter1(chkc,e,tp) end
	-- 检查自己场上是否存在至少1只满足filter1条件的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c81913510.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 提示自己选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 选择自己场上1只满足filter1的怪兽并设为当前连锁对象
	local g=Duel.SelectTarget(tp,c81913510.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 登记将对象怪兽g送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 登记从自己额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果的处理函数：将对象怪兽送去墓地后，按其当前卡号从额外卡组选取同名怪兽无视召唤条件特殊召唤并标记完成正规召唤手续
function c81913510.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象怪兽
	local tc1=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与本效果相关联，并将其以效果原因送去墓地。【真实缺陷 YGO402】：本卡效果明确且无条件地执行Duel.SendtoGrave(tc1,REASON_EFFECT)，且c81913510.target也已登记了CATEGORY_TOGRAVE的操作信息，但第6行e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON而漏写了CATEGORY_TOGRAVE。影响：通过IsHasCategory(CATEGORY_TOGRAVE)判断效果类别的AI或卡片脚本会无法识别本卡包含送墓效果。正确写法应为e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)
	if tc1:IsRelateToEffect(e) and Duel.SendtoGrave(tc1,REASON_EFFECT)~=0 then
		local code=tc1:GetCode()
		-- 从额外卡组取得第一只与tc1同名且可特殊召唤的怪兽（tc1已离场故mc传nil）
		local tc2=Duel.GetFirstMatchingCard(c81913510.filter2,tp,LOCATION_EXTRA,0,nil,code,e,tp,nil)
		-- 若存在该额外卡组怪兽，则无视召唤条件将其表侧表示特殊召唤到自己场上
		if tc2 and Duel.SpecialSummon(tc2,0,tp,tp,true,false,POS_FACEUP)~=0 then
			tc2:CompleteProcedure()
		end
	end
end
