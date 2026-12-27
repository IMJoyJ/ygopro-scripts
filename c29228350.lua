--ドラゴンレーザー
-- 效果：
-- 把自己场上表侧表示存在的「三角三」装备的1只「三角火龙」送去墓地，对方场上存在的怪兽全部破坏。
function c29228350.initial_effect(c)
	-- 把自己场上表侧表示存在的「三角三」装备的1只「三角火龙」送去墓地，对方场上存在的怪兽全部破坏。（注：第6行SetCategory漏标CATEGORY_TOGRAVE，仅写了CATEGORY_DESTROY，见第13项说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c29228350.target)
	e1:SetOperation(c29228350.activate)
	c:RegisterEffect(e1)
end
-- 定义取对象过滤条件：卡片必须为「三角火龙」(48568432)，且其当前装备对象为自己场上的「三角三」(12079734)
function c29228350.filter(c,tp)
	local ec=c:GetEquipTarget()
	return ec and c:IsCode(48568432) and ec:IsControler(tp) and ec:IsCode(12079734)
end
-- 定义发动时对象校验与存在性检查：验证魔陷区的已选对象仍满足filter条件，且对方场上至少存在1只怪兽
function c29228350.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and c29228350.filter(chkc,tp) end
	-- 发动检查：确认魔陷区中存在至少1只符合c29228350.filter条件的可取对象装备卡
	if chk==0 then return Duel.IsExistingTarget(c29228350.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,tp)
		-- 并确认对方怪兽区存在至少1只怪兽
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择要送去墓地的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从双方魔陷区选择1张满足c29228350.filter的卡作为效果对象（装备在自己场上「三角三」上的「三角火龙」）
	local g=Duel.SelectTarget(tp,c29228350.filter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,tp)
	-- 登记当前连锁的送去墓地操作信息（对象为所选的1张「三角火龙」）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 获取对方怪兽区所有怪兽卡片组
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 登记当前连锁的破坏操作信息（预计破坏对方场上当前数量的怪兽）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 定义效果处理逻辑：将作为对象的「三角火龙」送去墓地，若成功送墓则破坏对方场上全部怪兽（注：第31行存在SetCategory漏标CATEGORY_TOGRAVE的真实缺陷）
function c29228350.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡「三角火龙」
	local tc=Duel.GetFirstTarget()
	-- 【脚本缺陷 YGO402】效果处理中调用了 Duel.SendtoGrave(tc,REASON_EFFECT) 且 target 中也登记了 CATEGORY_TOGRAVE 操作信息，但第6行 e1:SetCategory(CATEGORY_DESTROY) 漏标了 CATEGORY_TOGRAVE。实战中会导致仅依赖效果 Category 判定是否包含送去墓地效果的卡片或 AI/检索逻辑无法识别本卡含有送墓处理。正确写法：将第6行改为 e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DESTROY)。
	if tc:IsRelateToEffect(e) and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 then
		-- 获取处理时对方怪兽区的所有怪兽卡片组
		local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
		-- 以效果原因破坏对方场上全部怪兽
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
